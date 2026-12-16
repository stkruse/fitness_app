import 'dart:async';

import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/application/auth_controller.dart';
import 'package:fitness_app/features/auth/application/auth_status_provider.dart';
import 'package:fitness_app/features/auth/data/auth_providers.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    addTearDown(auth.dispose);
  });

  group('AuthController', () {
    test('is loading while a request runs', () async {
      final gate = Completer<void>();
      auth.delay = () => gate.future;
      final subscription = container.listen(authControllerProvider, (_, _) {});
      addTearDown(subscription.close);

      final pending = container
          .read(authControllerProvider.notifier)
          .signIn(email: 'a@b.de', password: 'secret-password');
      expect(container.read(authControllerProvider), isTrue);

      gate.complete();
      await pending;
      expect(container.read(authControllerProvider), isFalse);
    });

    test('passes failures through and stops loading', () async {
      auth.signInResult = const Error(
        AuthFailure(AuthFailureReason.invalidCredentials),
      );
      final subscription = container.listen(authControllerProvider, (_, _) {});
      addTearDown(subscription.close);

      final result = await container
          .read(authControllerProvider.notifier)
          .signIn(email: 'a@b.de', password: 'wrong');

      expect(
        result,
        isA<Error<Object?>>().having(
          (e) => e.failure,
          'failure',
          const AuthFailure(AuthFailureReason.invalidCredentials),
        ),
      );
      expect(container.read(authControllerProvider), isFalse);
    });

    test('forwards every action to the repository', () async {
      final controller = container.read(authControllerProvider.notifier);

      await controller.signUp(email: 'a@b.de', password: 'p');
      await controller.sendPasswordResetEmail('a@b.de');
      await controller.updatePassword('p');
      await controller.signOut();
      await controller.deleteAccount();

      expect(auth.calls, [
        'signUp:a@b.de',
        'sendPasswordResetEmail:a@b.de',
        'updatePassword',
        'signOut',
        'deleteAccount',
      ]);
    });
  });

  group('authStatusProvider', () {
    test('starts with the current status and follows changes', () async {
      auth.emit(const SignedIn(testUser));
      final statuses = <AuthStatus>[];
      final subscription = container.listen(
        authStatusProvider,
        (_, next) => statuses.add(next),
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      auth.emit(const SignedOut());
      await pumpEventQueue();

      expect(statuses, const [SignedIn(testUser), SignedOut()]);
    });
  });
}
