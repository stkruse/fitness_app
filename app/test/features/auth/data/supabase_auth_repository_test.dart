import 'dart:async';

import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/data/account_deletion_api.dart';
import 'package:fitness_app/features/auth/data/supabase_auth_repository.dart';
import 'package:fitness_app/features/auth/domain/app_user.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/domain/auth_repository.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _MockGoTrueClient extends Mock implements supabase.GoTrueClient;

class _MockAccountDeletionApi extends Mock implements AccountDeletionApi;

const _redirectUrl = 'skaifit://auth-callback';
const _appUser = AppUser(id: 'user-1', email: 'alice@example.com');

supabase.User _user({List<supabase.UserIdentity>? identities}) => supabase.User(
  id: 'user-1',
  email: 'alice@example.com',
  appMetadata: const {},
  userMetadata: const {},
  aud: 'authenticated',
  createdAt: '2026-12-16T00:00:00Z',
  identities: identities,
);

supabase.Session _session() =>
    supabase.Session(accessToken: 'token', tokenType: 'bearer', user: _user());

const _identity = supabase.UserIdentity(
  id: 'identity-1',
  userId: 'user-1',
  identityData: {},
  identityId: 'identity-1',
  provider: 'email',
  createdAt: null,
  lastSignInAt: null,
);

void main() {
  late _MockGoTrueClient auth;
  late _MockAccountDeletionApi deletionApi;
  late StreamController<supabase.AuthState> authEvents;
  late SupabaseAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(supabase.UserAttributes());
    registerFallbackValue(supabase.OtpType.signup);
  });

  setUp(() {
    auth = _MockGoTrueClient();
    deletionApi = _MockAccountDeletionApi();
    authEvents = StreamController.broadcast();
    when(() => auth.onAuthStateChange).thenAnswer((_) => authEvents.stream);
    when(() => auth.signOut()).thenAnswer((_) async {});
    repository = SupabaseAuthRepository(
      auth: auth,
      accountDeletionApi: deletionApi,
      redirectUrl: _redirectUrl,
    );
  });

  tearDown(() => authEvents.close());

  group('signIn', () {
    test('returns the user and trims the email', () async {
      when(
        () => auth.signInWithPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => supabase.AuthResponse(session: _session()));

      final result = await repository.signIn(
        email: ' alice@example.com ',
        password: 'secret-password',
      );

      expect(result, const Success(_appUser));
      verify(
        () => auth.signInWithPassword(
          email: 'alice@example.com',
          password: 'secret-password',
        ),
      ).called(1);
    });

    test('maps wrong credentials to invalidCredentials', () async {
      when(
        () => auth.signInWithPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        const supabase.AuthApiException(
          'Invalid login credentials',
          statusCode: '400',
          code: 'invalid_credentials',
        ),
      );

      final result = await repository.signIn(email: 'a@b.de', password: 'x');

      expect(
        result,
        const Error<AppUser>(AuthFailure(AuthFailureReason.invalidCredentials)),
      );
    });
  });

  group('signUp', () {
    void stubSignUp(supabase.AuthResponse response) {
      when(
        () => auth.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
          emailRedirectTo: any(named: 'emailRedirectTo'),
        ),
      ).thenAnswer((_) async => response);
    }

    test('requires confirmation when no session is returned', () async {
      stubSignUp(supabase.AuthResponse(user: _user(identities: [_identity])));

      final result = await repository.signUp(
        email: 'alice@example.com',
        password: 'secret-password',
      );

      expect(result, const Success(SignUpOutcome.confirmationRequired));
      verify(
        () => auth.signUp(
          email: 'alice@example.com',
          password: 'secret-password',
          emailRedirectTo: _redirectUrl,
        ),
      ).called(1);
    });

    test('is signed in when a session is returned', () async {
      stubSignUp(supabase.AuthResponse(session: _session()));

      final result = await repository.signUp(
        email: 'alice@example.com',
        password: 'secret-password',
      );

      expect(result, const Success(SignUpOutcome.signedIn));
    });

    test('detects an already registered email', () async {
      stubSignUp(supabase.AuthResponse(user: _user(identities: [])));

      final result = await repository.signUp(
        email: 'alice@example.com',
        password: 'secret-password',
      );

      expect(
        result,
        const Error<SignUpOutcome>(
          AuthFailure(AuthFailureReason.emailAlreadyRegistered),
        ),
      );
    });
  });

  test('sendPasswordResetEmail uses the redirect URL', () async {
    when(
      () => auth.resetPasswordForEmail(
        any(),
        redirectTo: any(named: 'redirectTo'),
      ),
    ).thenAnswer((_) async {});

    final result = await repository.sendPasswordResetEmail(' a@b.de ');

    expect(result, isA<Success<void>>());
    verify(() => auth.resetPasswordForEmail('a@b.de', redirectTo: _redirectUrl))
        .called(1);
  });

  group('codes', () {
    test(
      'verifySignUpCode verifies a signup OTP and returns the user',
      () async {
        when(
          () => auth.verifyOTP(
            email: any(named: 'email'),
            token: any(named: 'token'),
            type: any(named: 'type'),
          ),
        ).thenAnswer((_) async => supabase.AuthResponse(session: _session()));

        final result = await repository.verifySignUpCode(
          email: ' alice@example.com ',
          code: ' 123456 ',
        );

        expect(result, const Success(_appUser));
        verify(
          () => auth.verifyOTP(
            email: 'alice@example.com',
            token: '123456',
            type: supabase.OtpType.signup,
          ),
        ).called(1);
      },
    );

    test('resendSignUpCode resends with the redirect URL', () async {
      when(
        () => auth.resend(
          email: any(named: 'email'),
          type: any(named: 'type'),
          emailRedirectTo: any(named: 'emailRedirectTo'),
        ),
      ).thenAnswer((_) async => supabase.ResendResponse());

      final result = await repository.resendSignUpCode('alice@example.com');

      expect(result, isA<Success<void>>());
      verify(
        () => auth.resend(
          email: 'alice@example.com',
          type: supabase.OtpType.signup,
          emailRedirectTo: _redirectUrl,
        ),
      ).called(1);
    });

    test('a verified reset code starts password recovery', () async {
      when(() => auth.currentUser).thenReturn(_user());
      when(
        () => auth.verifyOTP(
          email: any(named: 'email'),
          token: any(named: 'token'),
          type: any(named: 'type'),
        ),
      ).thenAnswer((_) async => supabase.AuthResponse(session: _session()));

      final result = await repository.verifyPasswordResetCode(
        email: 'alice@example.com',
        code: '123456',
      );

      expect(result, isA<Success<void>>());
      expect(repository.currentStatus, const PasswordRecovery(_appUser));
      verify(
        () => auth.verifyOTP(
          email: 'alice@example.com',
          token: '123456',
          type: supabase.OtpType.recovery,
        ),
      ).called(1);
    });

    test('a wrong reset code keeps the user signed out', () async {
      when(() => auth.currentUser).thenReturn(null);
      when(
        () => auth.verifyOTP(
          email: any(named: 'email'),
          token: any(named: 'token'),
          type: any(named: 'type'),
        ),
      ).thenThrow(
        const supabase.AuthApiException(
          'Token has expired or is invalid',
          code: 'otp_expired',
        ),
      );

      final result = await repository.verifyPasswordResetCode(
        email: 'alice@example.com',
        code: '000000',
      );

      expect(
        result,
        const Error<void>(AuthFailure(AuthFailureReason.invalidCode)),
      );
      when(() => auth.currentUser).thenReturn(_user());
      expect(repository.currentStatus, const SignedIn(_appUser));
    });
  });

  group('deleteAccount', () {
    test('deletes on the server, then signs out locally', () async {
      when(() => deletionApi.deleteOwnAccount()).thenAnswer((_) async {});

      final result = await repository.deleteAccount();

      expect(result, isA<Success<void>>());
      verifyInOrder([deletionApi.deleteOwnAccount, auth.signOut]);
    });

    test('keeps the session when the server call fails', () async {
      when(() => deletionApi.deleteOwnAccount())
          .thenThrow(const supabase.PostgrestException(message: 'boom'));

      final result = await repository.deleteAccount();

      expect(result, const Error<void>(AuthFailure(AuthFailureReason.unknown)));
      verifyNever(() => auth.signOut());
    });
  });

  group('status', () {
    test('currentStatus reflects the current user', () {
      when(() => auth.currentUser).thenReturn(null);
      expect(repository.currentStatus, const SignedOut());

      when(() => auth.currentUser).thenReturn(_user());
      expect(repository.currentStatus, const SignedIn(_appUser));
    });

    test('watchStatus follows sign-in, recovery and sign-out', () async {
      final statuses = <AuthStatus>[];
      final subscription = repository.watchStatus().listen(statuses.add);

      when(() => auth.updateUser(any()))
          .thenAnswer((_) async => supabase.UserResponse.fromJson(const {}));

      authEvents
        ..add(supabase.AuthState(supabase.AuthChangeEvent.signedIn, _session()))
        ..add(
          supabase.AuthState(
            supabase.AuthChangeEvent.passwordRecovery,
            _session(),
          ),
        );
      await pumpEventQueue();

      await repository.updatePassword('new-secret-password');
      authEvents
        ..add(
          supabase.AuthState(supabase.AuthChangeEvent.userUpdated, _session()),
        )
        ..add(
          const supabase.AuthState(supabase.AuthChangeEvent.signedOut, null),
        );
      await pumpEventQueue();
      await subscription.cancel();

      expect(statuses, const [
        SignedIn(_appUser),
        PasswordRecovery(_appUser),
        SignedIn(_appUser),
        SignedOut(),
      ]);
    });

    test('watchStatus survives stream errors', () async {
      final statuses = <AuthStatus>[];
      final subscription = repository.watchStatus().listen(statuses.add);

      authEvents
        ..addError(const supabase.AuthException('refresh failed'))
        ..add(
          const supabase.AuthState(supabase.AuthChangeEvent.signedOut, null),
        );
      await pumpEventQueue();
      await subscription.cancel();

      expect(statuses, const [SignedOut()]);
    });
  });

  group('mapAuthException', () {
    final cases = <(supabase.AuthException, AuthFailureReason)>[
      (supabase.AuthRetryableFetchException(), AuthFailureReason.network),
      (
        supabase.AuthWeakPasswordException(
          message: 'weak',
          statusCode: '422',
          reasons: ['pwned'],
        ),
        AuthFailureReason.weakPassword,
      ),
      (
        supabase.AuthSessionMissingException(),
        AuthFailureReason.sessionExpired,
      ),
      (
        const supabase.AuthApiException('x', code: 'email_not_confirmed'),
        AuthFailureReason.emailNotConfirmed,
      ),
      (
        const supabase.AuthApiException('x', code: 'email_exists'),
        AuthFailureReason.emailAlreadyRegistered,
      ),
      (
        const supabase.AuthApiException('x', code: 'same_password'),
        AuthFailureReason.samePassword,
      ),
      (
        const supabase.AuthApiException(
          'x',
          code: 'over_email_send_rate_limit',
        ),
        AuthFailureReason.rateLimited,
      ),
      (
        const supabase.AuthApiException('x', code: 'something_new'),
        AuthFailureReason.unknown,
      ),
    ];

    for (final (exception, reason) in cases) {
      test('maps ${exception.code ?? exception.runtimeType} to $reason', () {
        expect(mapAuthException(exception), reason);
      });
    }
  });
}
