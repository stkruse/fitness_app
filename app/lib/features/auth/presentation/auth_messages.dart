import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/domain/credentials_validator.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';

/// User-facing texts for auth failures and validation errors.
extension AuthMessages on AppLocalizations {
  String authFailureMessage(Failure failure) {
    final reason = failure is AuthFailure
        ? failure.reason
        : AuthFailureReason.unknown;
    return switch (reason) {
      AuthFailureReason.invalidCredentials => authErrorInvalidCredentials,
      AuthFailureReason.invalidCode => authErrorInvalidCode,
      AuthFailureReason.emailNotConfirmed => authErrorEmailNotConfirmed,
      AuthFailureReason.emailAlreadyRegistered =>
        authErrorEmailAlreadyRegistered,
      AuthFailureReason.weakPassword => authErrorWeakPassword,
      AuthFailureReason.samePassword => authErrorSamePassword,
      AuthFailureReason.rateLimited => authErrorRateLimited,
      AuthFailureReason.sessionExpired => authErrorSessionExpired,
      AuthFailureReason.network => authErrorNetwork,
      AuthFailureReason.unknown => authErrorUnknown,
    };
  }

  String? emailErrorMessage(EmailError? error) => switch (error) {
    null => null,
    EmailError.empty => emailEmptyError,
    EmailError.invalid => emailInvalidError,
  };

  String? codeErrorMessage(CodeError? error) => switch (error) {
    null => null,
    CodeError.empty => codeEmptyError,
    CodeError.invalid => codeInvalidError,
  };

  String? passwordErrorMessage(PasswordError? error) => switch (error) {
    null => null,
    PasswordError.empty => passwordEmptyError,
    PasswordError.tooShort => passwordTooShortError(
      CredentialsValidator.minPasswordLength,
    ),
    PasswordError.mismatch => passwordMismatchError,
  };
}
