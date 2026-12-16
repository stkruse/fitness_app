import 'dart:async';

import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/data/account_deletion_api.dart';
import 'package:fitness_app/features/auth/domain/app_user.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/domain/auth_repository.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// [AuthRepository] backed by Supabase Auth.
final class SupabaseAuthRepository implements AuthRepository {
  new({
    required this._auth,
    required this._accountDeletionApi,
    this.redirectUrl,
  });

  final supabase.GoTrueClient _auth;
  final AccountDeletionApi _accountDeletionApi;

  /// Where links in auth emails lead, e.g. `skaifit://auth-callback`.
  /// `null` uses the site URL configured in Supabase (used on the web).
  final String? redirectUrl;

  /// Set while the user follows a password reset link and has not yet
  /// chosen a new password.
  bool _isRecoveringPassword = false;

  @override
  AuthStatus get currentStatus => _statusFor(_auth.currentUser);

  @override
  Stream<AuthStatus> watchStatus() => _auth.onAuthStateChange
      .map((state) {
        if (state.event == supabase.AuthChangeEvent.passwordRecovery) {
          _isRecoveringPassword = true;
        } else if (state.event == supabase.AuthChangeEvent.signedOut) {
          _isRecoveringPassword = false;
        }
        return _statusFor(state.session?.user);
      })
      // Errors such as an expired refresh token also emit a signed-out
      // event, so the stream itself only needs to stay alive.
      .handleError((Object _) {})
      .distinct();

  AuthStatus _statusFor(supabase.User? user) {
    if (user == null) return const SignedOut();
    final appUser = _toAppUser(user);
    return _isRecoveringPassword
        ? PasswordRecovery(appUser)
        : SignedIn(appUser);
  }

  @override
  Future<Result<SignUpOutcome>> signUp({
    required String email,
    required String password,
  }) => _guard(() async {
    final response = await _auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: redirectUrl,
    );
    final user = response.user;
    // With email confirmation on, Supabase hides whether an address is
    // already registered and returns a user without identities instead.
    if (user != null && (user.identities?.isEmpty ?? false)) {
      throw const supabase.AuthApiException(
        'User already registered',
        code: 'user_already_exists',
      );
    }
    return response.session == null
        ? SignUpOutcome.confirmationRequired
        : SignUpOutcome.signedIn;
  });

  @override
  Future<Result<AppUser>> verifySignUpCode({
    required String email,
    required String code,
  }) => _guard(() async {
    final response = await _auth.verifyOTP(
      email: email.trim(),
      token: code.trim(),
      type: supabase.OtpType.signup,
    );
    final user = response.user;
    if (user == null) {
      throw const supabase.AuthException('Verification returned no user');
    }
    return _toAppUser(user);
  });

  @override
  Future<Result<void>> resendSignUpCode(String email) => _guard(
    () => _auth.resend(
      email: email.trim(),
      type: supabase.OtpType.signup,
      emailRedirectTo: redirectUrl,
    ),
  );

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) => _guard(() async {
    final response = await _auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const supabase.AuthException('Sign-in returned no user');
    }
    return _toAppUser(user);
  });

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) => _guard(
    () => _auth.resetPasswordForEmail(email.trim(), redirectTo: redirectUrl),
  );

  @override
  Future<Result<void>> verifyPasswordResetCode({
    required String email,
    required String code,
  }) => _guard(() async {
    // Mark the recovery before the session arrives, so that listeners never
    // see a plain signed-in status in between.
    _isRecoveringPassword = true;
    try {
      await _auth.verifyOTP(
        email: email.trim(),
        token: code.trim(),
        type: supabase.OtpType.recovery,
      );
    } on Object {
      _isRecoveringPassword = false;
      rethrow;
    }
  });

  @override
  Future<Result<void>> updatePassword(String newPassword) => _guard(() async {
    await _auth.updateUser(supabase.UserAttributes(password: newPassword));
    _isRecoveringPassword = false;
  });

  @override
  Future<Result<void>> signOut() => _guard(() async {
    _isRecoveringPassword = false;
    await _auth.signOut();
  });

  @override
  Future<Result<void>> deleteAccount() => _guard(() async {
    await _accountDeletionApi.deleteOwnAccount();
    // The server session is gone with the user; clear the local one.
    await _auth.signOut();
  });

  static AppUser _toAppUser(supabase.User user) =>
      AppUser(id: user.id, email: user.email ?? '');

  /// Runs [action] and converts auth exceptions into [AuthFailure]s.
  static Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on supabase.AuthException catch (e) {
      return Error(AuthFailure(mapAuthException(e), e.message));
    } on supabase.PostgrestException catch (e) {
      return Error(AuthFailure(AuthFailureReason.unknown, e.message));
    } on TimeoutException catch (e) {
      return Error(
        AuthFailure(AuthFailureReason.network, e.message ?? 'Timeout'),
      );
    }
  }
}

/// Maps a Supabase auth error to an [AuthFailureReason].
AuthFailureReason mapAuthException(supabase.AuthException exception) {
  if (exception is supabase.AuthRetryableFetchException) {
    return AuthFailureReason.network;
  }
  if (exception is supabase.AuthWeakPasswordException) {
    return AuthFailureReason.weakPassword;
  }
  if (exception is supabase.AuthSessionMissingException) {
    return AuthFailureReason.sessionExpired;
  }
  return switch (exception.code) {
    'invalid_credentials' => AuthFailureReason.invalidCredentials,
    'otp_expired' => AuthFailureReason.invalidCode,
    'email_not_confirmed' => AuthFailureReason.emailNotConfirmed,
    'user_already_exists' ||
    'email_exists' => AuthFailureReason.emailAlreadyRegistered,
    'weak_password' => AuthFailureReason.weakPassword,
    'same_password' => AuthFailureReason.samePassword,
    'over_email_send_rate_limit' ||
    'over_request_rate_limit' => AuthFailureReason.rateLimited,
    'session_not_found' ||
    'refresh_token_not_found' => AuthFailureReason.sessionExpired,
    _ => AuthFailureReason.unknown,
  };
}
