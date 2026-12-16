import 'package:fitness_app/core/result/result.dart';

/// Why an authentication request failed.
enum AuthFailureReason {
  invalidCredentials,
  invalidCode,
  emailNotConfirmed,
  emailAlreadyRegistered,
  weakPassword,
  samePassword,
  rateLimited,
  sessionExpired,
  network,
  unknown,
}

/// A failed authentication request.
final class AuthFailure extends Failure {
  const new(this.reason, [String message = '']) : super(message);

  final AuthFailureReason reason;

  @override
  bool operator ==(Object other) =>
      other is AuthFailure && other.reason == reason;

  @override
  int get hashCode => Object.hash(AuthFailure, reason);

  @override
  String toString() => 'AuthFailure(${reason.name}: $message)';
}
