/// Client-side checks for email addresses and passwords.
///
/// The server enforces the same rules; these checks only give fast feedback.
abstract final class CredentialsValidator {
  /// Must match the `minimum_password_length` of the Supabase project.
  static const minPasswordLength = 10;

  /// Email codes have 6 digits by default; Supabase allows up to 10.
  static final _codePattern = RegExp(r'^\d{6,10}$');

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static EmailError? validateEmail(String email) {
    final value = email.trim();
    if (value.isEmpty) return EmailError.empty;
    if (!_emailPattern.hasMatch(value)) return EmailError.invalid;
    return null;
  }

  static CodeError? validateCode(String code) {
    final value = code.trim();
    if (value.isEmpty) return CodeError.empty;
    if (!_codePattern.hasMatch(value)) return CodeError.invalid;
    return null;
  }

  static PasswordError? validatePassword(String password) {
    if (password.isEmpty) return PasswordError.empty;
    if (password.length < minPasswordLength) return PasswordError.tooShort;
    return null;
  }

  static PasswordError? validatePasswordConfirmation(
    String password,
    String confirmation,
  ) => password == confirmation ? null : PasswordError.mismatch;
}

enum EmailError { empty, invalid }

enum PasswordError { empty, tooShort, mismatch }

enum CodeError { empty, invalid }
