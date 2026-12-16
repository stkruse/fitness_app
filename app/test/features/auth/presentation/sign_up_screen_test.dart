import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/presentation/sign_up_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());
  tearDown(() => auth.dispose());

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder submit() => find.widgetWithText(FilledButton, 'Create account');

  Future<void> fillForm(
    WidgetTester tester, {
    String password = 'secret-password',
    String? confirmation,
  }) async {
    await tester.enterText(field('Email'), 'alice@example.com');
    await tester.enterText(field('Password'), password);
    await tester.enterText(field('Repeat password'), confirmation ?? password);
  }

  testWidgets('requires a password of at least 10 characters', (tester) async {
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);

    await fillForm(tester, password: 'short');
    await tester.tap(submit());
    await tester.pump();

    expect(find.text('Use at least 10 characters.'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('requires matching passwords', (tester) async {
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);

    await fillForm(tester, confirmation: 'other-password');
    await tester.tap(submit());
    await tester.pump();

    expect(find.text('The passwords do not match.'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('asks for the code from the email after sign-up', (tester) async {
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);

    await fillForm(tester);
    await tester.tap(submit());
    await tester.pumpAndSettle();

    expect(auth.calls, ['signUp:alice@example.com']);
    expect(find.text('Check your inbox'), findsOneWidget);
    expect(find.textContaining('alice@example.com'), findsOneWidget);

    await tester.enterText(field('Code from the email'), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pumpAndSettle();

    expect(auth.calls.last, 'verifySignUpCode:alice@example.com:123456');
  });

  testWidgets('offers to sign in after confirming via the link', (
    tester,
  ) async {
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);
    await fillForm(tester);
    await tester.tap(submit());
    await tester.pumpAndSettle();

    expect(find.text('Confirmed via the link? Sign in'), findsOneWidget);
  });

  testWidgets('rejects codes that are not 6 to 10 digits', (tester) async {
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);
    await fillForm(tester);
    await tester.tap(submit());
    await tester.pumpAndSettle();

    await tester.enterText(field('Code from the email'), '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pump();

    expect(find.text('The code consists of 6 to 10 digits.'), findsOneWidget);
    expect(auth.calls, ['signUp:alice@example.com']);
  });

  testWidgets('shows when the code is wrong', (tester) async {
    auth.verifySignUpCodeResult = const Error(
      AuthFailure(AuthFailureReason.invalidCode),
    );
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);
    await fillForm(tester);
    await tester.tap(submit());
    await tester.pumpAndSettle();

    await tester.enterText(field('Code from the email'), '000000');
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'This code is wrong or has expired. Request a new email if needed.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('sends the confirmation email again', (tester) async {
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);
    await fillForm(tester);
    await tester.tap(submit());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send email again'));
    await tester.pumpAndSettle();

    expect(auth.calls.last, 'resendSignUpCode:alice@example.com');
    expect(find.text('We sent you a new email.'), findsOneWidget);
  });

  testWidgets('shows when the email is already registered', (tester) async {
    auth.signUpResult = const Error(
      AuthFailure(AuthFailureReason.emailAlreadyRegistered),
    );
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);

    await fillForm(tester);
    await tester.tap(submit());
    await tester.pump();

    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
  });
}
