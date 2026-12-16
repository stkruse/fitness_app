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

  testWidgets('asks to confirm the email after sign-up', (tester) async {
    await tester.pumpApp(const SignUpScreen(), authRepository: auth);

    await fillForm(tester);
    await tester.tap(submit());
    await tester.pumpAndSettle();

    expect(auth.calls, ['signUp:alice@example.com']);
    expect(find.text('Check your inbox'), findsOneWidget);
    expect(find.textContaining('alice@example.com'), findsOneWidget);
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
