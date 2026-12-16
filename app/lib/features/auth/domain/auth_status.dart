import 'package:fitness_app/features/auth/domain/app_user.dart';
import 'package:meta/meta.dart';

/// Where the user stands with authentication.
@immutable
sealed class AuthStatus {
  const new();
}

/// Nobody is signed in.
final class SignedOut extends AuthStatus {
  const new();

  @override
  bool operator ==(Object other) => other is SignedOut;

  @override
  int get hashCode => (SignedOut).hashCode;
}

/// A user is signed in.
final class SignedIn extends AuthStatus {
  const new(this.user);

  final AppUser user;

  @override
  bool operator ==(Object other) => other is SignedIn && other.user == user;

  @override
  int get hashCode => Object.hash(SignedIn, user);
}

/// The user opened a password reset link and must choose a new password
/// before using the app.
final class PasswordRecovery extends AuthStatus {
  const new(this.user);

  final AppUser user;

  @override
  bool operator ==(Object other) =>
      other is PasswordRecovery && other.user == user;

  @override
  int get hashCode => Object.hash(PasswordRecovery, user);
}
