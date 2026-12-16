import 'package:fitness_app/core/result/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    const success = Success<int>(2);
    const error = Error<int>(NetworkFailure('offline'));

    test('fold calls onSuccess for a Success', () {
      final value = success.fold(
        onSuccess: (value) => 'value $value',
        onFailure: (failure) => 'failure',
      );

      expect(value, 'value 2');
    });

    test('fold calls onFailure for an Error', () {
      final value = error.fold(
        onSuccess: (value) => 'value',
        onFailure: (failure) => failure.message,
      );

      expect(value, 'offline');
    });

    test('map transforms a Success', () {
      expect(success.map((value) => value * 3), const Success<int>(6));
    });

    test('map keeps an Error untouched', () {
      expect(
        error.map((value) => value * 3),
        const Error<int>(NetworkFailure('offline')),
      );
    });

    test('compares by value', () {
      expect(success, const Success<int>(2));
      expect(success.hashCode, const Success<int>(2).hashCode);
      expect(error, const Error<int>(NetworkFailure('offline')));
      expect(
        error.hashCode,
        const Error<int>(NetworkFailure('offline')).hashCode,
      );
      expect(success.toString(), 'Success(2)');
      expect(error.toString(), 'Error(NetworkFailure(offline))');
    });

    test('valueOrNull returns the value or null', () {
      expect(success.valueOrNull, 2);
      expect(error.valueOrNull, isNull);
    });
  });

  group('Failure', () {
    test('is equal when type and message match', () {
      expect(
        const ValidationFailure('too short'),
        const ValidationFailure('too short'),
      );
    });

    test('has a matching hash code', () {
      expect(
        const ValidationFailure('x').hashCode,
        const ValidationFailure('x').hashCode,
      );
    });

    test('is not equal when the type differs', () {
      expect(const ValidationFailure('x'), isNot(const NotFoundFailure('x')));
    });

    test('toString names the failure type', () {
      expect(
        const UnauthorizedFailure('expired').toString(),
        'UnauthorizedFailure(expired)',
      );
    });
  });
}
