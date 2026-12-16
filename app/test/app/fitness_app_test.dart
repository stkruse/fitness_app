import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:fitness_app/features/auth/presentation/reset_password_screen.dart';
import 'package:fitness_app/features/auth/presentation/sign_in_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());
  tearDown(() => auth.dispose());

  group('FitnessApp when signed in', () {
    setUp(() => auth.emit(const SignedIn(testUser)));

    testWidgets('starts on the plans screen', (tester) async {
      await tester.pumpFitnessApp(auth);

      expect(find.text('No plans yet'), findsOneWidget);
    });

    testWidgets('uses a bottom navigation bar on phones', (tester) async {
      tester.setScreenSize(const Size(390, 844));
      await tester.pumpFitnessApp(auth);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('uses a navigation rail on wide screens', (tester) async {
      tester.setScreenSize(const Size(1024, 768));
      await tester.pumpFitnessApp(auth);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('navigates between sections', (tester) async {
      tester.setScreenSize(const Size(390, 844));
      await tester.pumpFitnessApp(auth);

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(find.text('No workouts yet'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Signed in as alice@example.com'), findsOneWidget);

      await tester.tap(find.text('Plans'));
      await tester.pumpAndSettle();
      expect(find.text('No plans yet'), findsOneWidget);
    });

    testWidgets('returns to sign-in after signing out', (tester) async {
      tester.setScreenSize(const Size(390, 844));
      await tester.pumpFitnessApp(auth);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });

  group('FitnessApp when signed out', () {
    testWidgets('starts on the sign-in screen', (tester) async {
      await tester.pumpFitnessApp(auth);

      expect(find.byType(SignInScreen), findsOneWidget);
    });

    testWidgets('opens the plans after signing in', (tester) async {
      await tester.pumpFitnessApp(auth);

      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.de');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('No plans yet'), findsOneWidget);
    });

    testWidgets('opens the reset screen after entering a reset code', (
      tester,
    ) async {
      await tester.pumpFitnessApp(auth);

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'alice@example.com');
      await tester.tap(find.widgetWithText(FilledButton, 'Send code'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '123456');
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      expect(find.byType(ResetPasswordScreen), findsOneWidget);
    });

    testWidgets('opens the reset screen from a recovery link', (tester) async {
      await tester.pumpFitnessApp(auth);

      auth.emit(const PasswordRecovery(testUser));
      await tester.pumpAndSettle();

      expect(find.byType(ResetPasswordScreen), findsOneWidget);
    });
  });
}
