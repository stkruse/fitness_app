import 'package:fitness_app/features/auth/domain/credentials_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateEmail', () {
    test('accepts valid addresses, ignoring surrounding spaces', () {
      expect(CredentialsValidator.validateEmail('a@b.de'), isNull);
      expect(
        CredentialsValidator.validateEmail(' max.mustermann@web.de '),
        isNull,
      );
    });

    test('rejects empty input', () {
      expect(CredentialsValidator.validateEmail('  '), EmailError.empty);
    });

    for (final email in ['abc', 'a@b', '@b.de', 'a b@c.de', 'a@@b.de']) {
      test('rejects "$email"', () {
        expect(CredentialsValidator.validateEmail(email), EmailError.invalid);
      });
    }
  });

  group('validateCode', () {
    test('accepts 6 to 10 digits, ignoring surrounding spaces', () {
      expect(CredentialsValidator.validateCode('123456'), isNull);
      expect(CredentialsValidator.validateCode(' 1234567890 '), isNull);
    });

    test('rejects empty input', () {
      expect(CredentialsValidator.validateCode(''), CodeError.empty);
    });

    for (final code in ['12345', '12345678901', '12a456']) {
      test('rejects "$code"', () {
        expect(CredentialsValidator.validateCode(code), CodeError.invalid);
      });
    }
  });

  group('validatePassword', () {
    test('rejects empty input', () {
      expect(CredentialsValidator.validatePassword(''), PasswordError.empty);
    });

    test('rejects passwords shorter than the minimum length', () {
      expect(
        CredentialsValidator.validatePassword('a' * 9),
        PasswordError.tooShort,
      );
    });

    test('accepts passwords of the minimum length', () {
      expect(CredentialsValidator.validatePassword('a' * 10), isNull);
    });
  });

  group('validatePasswordConfirmation', () {
    test('accepts matching passwords', () {
      expect(
        CredentialsValidator.validatePasswordConfirmation('abc', 'abc'),
        isNull,
      );
    });

    test('rejects different passwords', () {
      expect(
        CredentialsValidator.validatePasswordConfirmation('abc', 'abd'),
        PasswordError.mismatch,
      );
    });
  });
}
