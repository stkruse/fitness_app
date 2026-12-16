import 'dart:async';

import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/domain/app_user.dart';
import 'package:fitness_app/features/auth/domain/auth_repository.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';

const testUser = AppUser(id: 'user-1', email: 'alice@example.com');

/// In-memory [AuthRepository] for widget and application tests.
///
/// Set the `*Result` fields to control what the next call returns, and read
/// the `calls` list to check what the UI requested.
final class FakeAuthRepository implements AuthRepository {
  new({AuthStatus initialStatus = const SignedOut()}) : _status = initialStatus;

  final _controller = StreamController<AuthStatus>.broadcast();
  AuthStatus _status;

  final calls = <String>[];

  Result<AppUser> signInResult = const Success(testUser);
  Result<SignUpOutcome> signUpResult = const Success(
    SignUpOutcome.confirmationRequired,
  );
  Result<AppUser> verifySignUpCodeResult = const Success(testUser);
  Result<void> resendSignUpCodeResult = const Success(null);
  Result<void> sendPasswordResetResult = const Success(null);
  Result<void> verifyPasswordResetCodeResult = const Success(null);
  Result<void> updatePasswordResult = const Success(null);
  Result<void> signOutResult = const Success(null);
  Result<void> deleteAccountResult = const Success(null);

  /// Completes pending calls. Replace it to hold a call in flight.
  Future<void> Function() delay = () async {};

  /// Changes the status and notifies listeners, like the real backend.
  void emit(AuthStatus status) {
    _status = status;
    _controller.add(status);
  }

  @override
  AuthStatus get currentStatus => _status;

  @override
  Stream<AuthStatus> watchStatus() => _controller.stream;

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    calls.add('signIn:$email');
    await delay();
    if (signInResult case Success(:final value)) emit(SignedIn(value));
    return signInResult;
  }

  @override
  Future<Result<SignUpOutcome>> signUp({
    required String email,
    required String password,
  }) async {
    calls.add('signUp:$email');
    await delay();
    return signUpResult;
  }

  @override
  Future<Result<AppUser>> verifySignUpCode({
    required String email,
    required String code,
  }) async {
    calls.add('verifySignUpCode:$email:$code');
    await delay();
    if (verifySignUpCodeResult case Success(:final value)) {
      emit(SignedIn(value));
    }
    return verifySignUpCodeResult;
  }

  @override
  Future<Result<void>> resendSignUpCode(String email) async {
    calls.add('resendSignUpCode:$email');
    await delay();
    return resendSignUpCodeResult;
  }

  @override
  Future<Result<void>> verifyPasswordResetCode({
    required String email,
    required String code,
  }) async {
    calls.add('verifyPasswordResetCode:$email:$code');
    await delay();
    if (verifyPasswordResetCodeResult is Success) {
      emit(const PasswordRecovery(testUser));
    }
    return verifyPasswordResetCodeResult;
  }

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    calls.add('sendPasswordResetEmail:$email');
    await delay();
    return sendPasswordResetResult;
  }

  @override
  Future<Result<void>> updatePassword(String newPassword) async {
    calls.add('updatePassword');
    await delay();
    if (updatePasswordResult is Success && _status is PasswordRecovery) {
      emit(SignedIn((_status as PasswordRecovery).user));
    }
    return updatePasswordResult;
  }

  @override
  Future<Result<void>> signOut() async {
    calls.add('signOut');
    await delay();
    emit(const SignedOut());
    return signOutResult;
  }

  @override
  Future<Result<void>> deleteAccount() async {
    calls.add('deleteAccount');
    await delay();
    if (deleteAccountResult is Success) emit(const SignedOut());
    return deleteAccountResult;
  }

  Future<void> dispose() => _controller.close();
}
