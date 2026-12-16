import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/domain/app_user.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';

/// What happened after a successful sign-up request.
enum SignUpOutcome {
  /// The account is active and the user is signed in.
  signedIn,

  /// The user must confirm the email address before signing in.
  confirmationRequired,
}

/// Authentication with email and password.
///
/// Failures are returned as `Error` results with an `AuthFailure`.
abstract interface class AuthRepository {
  /// The current status. Emits on sign-in, sign-out and password recovery.
  Stream<AuthStatus> watchStatus();

  /// The status right now, without waiting for the stream.
  AuthStatus get currentStatus;

  Future<Result<SignUpOutcome>> signUp({
    required String email,
    required String password,
  });

  /// Confirms the email address with the code from the sign-up email and
  /// signs the user in.
  Future<Result<AppUser>> verifySignUpCode({
    required String email,
    required String code,
  });

  /// Sends the sign-up confirmation email again.
  Future<Result<void>> resendSignUpCode(String email);

  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  /// Sends an email with a code (and, on mobile, a link that opens the app)
  /// to choose a new password.
  Future<Result<void>> sendPasswordResetEmail(String email);

  /// Verifies the code from the password reset email. On success the status
  /// changes to `PasswordRecovery` until a new password is set.
  Future<Result<void>> verifyPasswordResetCode({
    required String email,
    required String code,
  });

  /// Sets a new password for the signed-in user.
  Future<Result<void>> updatePassword(String newPassword);

  Future<Result<void>> signOut();

  /// Deletes the account and all its data permanently, then signs out.
  Future<Result<void>> deleteAccount();
}
