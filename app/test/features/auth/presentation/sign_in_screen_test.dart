import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/presentation/sign_in_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());
  tearDown(() => auth.dispose());

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder submit() => find.widgetWithText(FilledButton, 'Sign in');

  testWidgets('validates the input before sending', (tester) async {
    await tester.pumpApp(const SignInScreen(), authRepository: auth);

    await tester.tap(submit());
    await tester.pump();

    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('signs in with the entered credentials', (tester) async {
    await tester.pumpApp(const SignInScreen(), authRepository: auth);

    await tester.enterText(field('Email'), 'alice@example.com');
    await tester.enterText(field('Password'), 'secret-password');
    await tester.tap(submit());
    await tester.pump();

    expect(auth.calls, ['signIn:alice@example.com']);
  });

  testWidgets('shows a readable error when sign-in fails', (tester) async {
    auth.signInResult = const Error(
      AuthFailure(AuthFailureReason.invalidCredentials),
    );
    await tester.pumpApp(const SignInScreen(), authRepository: auth);

    await tester.enterText(field('Email'), 'alice@example.com');
    await tester.enterText(field('Password'), 'wrong');
    await tester.tap(submit());
    await tester.pump();

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('toggles password visibility', (tester) async {
    await tester.pumpApp(const SignInScreen(), authRepository: auth);
    EditableText passwordText() => tester.widget<EditableText>(
      find.descendant(
        of: field('Password'),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordText().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(passwordText().obscureText, isFalse);
  });

  testWidgets('is translated to German', (tester) async {
    await tester.pumpApp(
      const SignInScreen(),
      authRepository: auth,
      locale: const Locale('de'),
    );

    expect(find.text('Willkommen zurück'), findsOneWidget);
    expect(find.text('Passwort vergessen?'), findsOneWidget);
  });
}
