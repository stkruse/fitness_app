import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/data/auth_providers.dart';
import 'package:fitness_app/features/auth/domain/app_user.dart';
import 'package:fitness_app/features/auth/domain/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

/// Runs auth actions for the screens and tracks whether one is in progress.
///
/// The state is `true` while a request is running, so screens can disable
/// their buttons. Each action returns its [Result] for the screen to show.
@riverpod
class AuthController extends _$AuthController {
  @override
  bool build() => false;

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) => _run(() => _repository.signIn(email: email, password: password));

  Future<Result<SignUpOutcome>> signUp({
    required String email,
    required String password,
  }) => _run(() => _repository.signUp(email: email, password: password));

  Future<Result<AppUser>> verifySignUpCode({
    required String email,
    required String code,
  }) => _run(() => _repository.verifySignUpCode(email: email, code: code));

  Future<Result<void>> resendSignUpCode(String email) =>
      _run(() => _repository.resendSignUpCode(email));

  Future<Result<void>> verifyPasswordResetCode({
    required String email,
    required String code,
  }) =>
      _run(() => _repository.verifyPasswordResetCode(email: email, code: code));

  Future<Result<void>> sendPasswordResetEmail(String email) =>
      _run(() => _repository.sendPasswordResetEmail(email));

  Future<Result<void>> updatePassword(String newPassword) =>
      _run(() => _repository.updatePassword(newPassword));

  Future<Result<void>> signOut() => _run(_repository.signOut);

  Future<Result<void>> deleteAccount() => _run(_repository.deleteAccount);

  Future<Result<T>> _run<T>(Future<Result<T>> Function() action) async {
    state = true;
    try {
      return await action();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
