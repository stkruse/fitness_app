import 'package:meta/meta.dart';

/// A typed outcome of an operation that can fail.
///
/// Use cases and repositories return a [Result] instead of throwing, so that
/// callers must handle the failure case explicitly.
@immutable
sealed class Result<T> {
  const new();

  /// Returns the value of [onSuccess] or [onFailure], depending on the case.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) => switch (this) {
    Success<T>(:final value) => onSuccess(value),
    Error<T>(:final failure) => onFailure(failure),
  };

  /// Transforms the success value and keeps a failure untouched.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Success<T>(:final value) => Success(transform(value)),
    Error<T>(:final failure) => Error(failure),
  };

  /// The value if this is a [Success], otherwise `null`.
  T? get valueOrNull => switch (this) {
    Success<T>(:final value) => value,
    Error<T>() => null,
  };
}

/// The successful case of a [Result].
final class Success<T> extends Result<T> {
  const new(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Success<T> && other.value == value;

  @override
  int get hashCode => Object.hash(Success<T>, value);

  @override
  String toString() => 'Success($value)';
}

/// The failed case of a [Result].
final class Error<T> extends Result<T> {
  const new(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      other is Error<T> && other.failure == failure;

  @override
  int get hashCode => Object.hash(Error<T>, failure);

  @override
  String toString() => 'Error($failure)';
}

/// Base type for all expected failures in the app.
///
/// Features add their own subclasses where they need more detail.
@immutable
sealed class Failure {
  const new(this.message);

  /// A technical description for logs. Not shown to users.
  final String message;

  @override
  bool operator ==(Object other) =>
      other.runtimeType == runtimeType &&
      other is Failure &&
      other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() => '$_name($message)';

  String get _name => switch (this) {
    NetworkFailure() => 'NetworkFailure',
    UnauthorizedFailure() => 'UnauthorizedFailure',
    NotFoundFailure() => 'NotFoundFailure',
    ValidationFailure() => 'ValidationFailure',
    UnexpectedFailure() => 'UnexpectedFailure',
  };
}

/// The device has no connection or the backend is unreachable.
final class NetworkFailure extends Failure {
  const new(super.message);
}

/// The user is not signed in or the session has expired.
final class UnauthorizedFailure extends Failure {
  const new(super.message);
}

/// The requested entity does not exist or is not visible to the user.
final class NotFoundFailure extends Failure {
  const new(super.message);
}

/// Input did not pass validation.
final class ValidationFailure extends Failure {
  const new(super.message);
}

/// Anything that was not anticipated.
final class UnexpectedFailure extends Failure {
  const new(super.message);
}
