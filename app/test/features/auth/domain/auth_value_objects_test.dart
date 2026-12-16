import 'package:fitness_app/features/auth/domain/app_user.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const alice = AppUser(id: '1', email: 'alice@example.com');
  const bob = AppUser(id: '2', email: 'bob@example.com');

  test('AppUser compares by value and hides the email in logs', () {
    expect(alice, const AppUser(id: '1', email: 'alice@example.com'));
    expect(
      alice.hashCode,
      const AppUser(id: '1', email: 'alice@example.com').hashCode,
    );
    expect(alice, isNot(bob));
    expect(alice.toString(), isNot(contains('alice@example.com')));
  });

  test('AuthStatus values compare by type and user', () {
    expect(const SignedOut(), const SignedOut());
    expect(const SignedOut().hashCode, const SignedOut().hashCode);
    expect(const SignedIn(alice), const SignedIn(alice));
    expect(const SignedIn(alice).hashCode, const SignedIn(alice).hashCode);
    expect(const SignedIn(alice), isNot(const SignedIn(bob)));
    expect(const PasswordRecovery(alice), const PasswordRecovery(alice));
    expect(
      const PasswordRecovery(alice).hashCode,
      const PasswordRecovery(alice).hashCode,
    );
    expect(const PasswordRecovery(alice), isNot(const SignedIn(alice)));
  });

  test('AuthFailure compares by reason only', () {
    const failure = AuthFailure(AuthFailureReason.network, 'timeout');

    expect(failure, const AuthFailure(AuthFailureReason.network, 'other'));
    expect(
      failure.hashCode,
      const AuthFailure(AuthFailureReason.network).hashCode,
    );
    expect(failure, isNot(const AuthFailure(AuthFailureReason.unknown)));
    expect(failure.toString(), 'AuthFailure(network: timeout)');
  });
}
