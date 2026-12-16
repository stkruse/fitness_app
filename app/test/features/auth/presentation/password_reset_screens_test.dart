import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/presentation/forgot_password_screen.dart';
import 'package:fitness_app/features/auth/presentation/reset_password_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());
  tearDown(() => auth.dispose());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  group('ForgotPasswordScreen', () {
    testWidgets('sends the email and verifies the code', (tester) async {
      await tester.pumpApp(const ForgotPasswordScreen(), authRepository: auth);

      await tester.enterText(field('Email'), 'alice@example.com');
      await tester.tap(find.widgetWithText(FilledButton, 'Send code'));
      await tester.pumpAndSettle();

      expect(auth.calls, ['sendPasswordResetEmail:alice@example.com']);
      expect(find.text('Check your inbox'), findsOneWidget);

      await tester.enterText(field('Code from the email'), '654321');
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      expect(
        auth.calls.last,
        'verifyPasswordResetCode:alice@example.com:654321',
      );
    });

    testWidgets('shows rate limit errors', (tester) async {
      auth.sendPasswordResetResult = const Error(
        AuthFailure(AuthFailureReason.rateLimited),
      );
      await tester.pumpApp(const ForgotPasswordScreen(), authRepository: auth);

      await tester.enterText(field('Email'), 'alice@example.com');
      await tester.tap(find.widgetWithText(FilledButton, 'Send code'));
      await tester.pumpAndSettle();

      expect(
        find.text('Too many attempts. Please wait a moment and try again.'),
        findsOneWidget,
      );
    });
  });

  group('ResetPasswordScreen', () {
    testWidgets('saves a valid new password', (tester) async {
      await tester.pumpApp(const ResetPasswordScreen(), authRepository: auth);

      await tester.enterText(field('New password'), 'new-secret-password');
      await tester.enterText(field('Repeat password'), 'new-secret-password');
      await tester.tap(find.widgetWithText(FilledButton, 'Save password'));
      await tester.pumpAndSettle();

      expect(auth.calls, ['updatePassword']);
      expect(find.text('Your password has been changed.'), findsOneWidget);
    });

    testWidgets('shows when the new password equals the old one', (
      tester,
    ) async {
      auth.updatePasswordResult = const Error(
        AuthFailure(AuthFailureReason.samePassword),
      );
      await tester.pumpApp(const ResetPasswordScreen(), authRepository: auth);

      await tester.enterText(field('New password'), 'old-secret-password');
      await tester.enterText(field('Repeat password'), 'old-secret-password');
      await tester.tap(find.widgetWithText(FilledButton, 'Save password'));
      await tester.pumpAndSettle();

      expect(
        find.text('The new password must differ from the old one.'),
        findsOneWidget,
      );
    });
  });
}
