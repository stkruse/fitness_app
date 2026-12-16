import 'package:fitness_app/core/result/result.dart';
import 'package:fitness_app/features/auth/domain/auth_failure.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:fitness_app/features/profile/presentation/profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(
    () => auth = FakeAuthRepository(initialStatus: const SignedIn(testUser)),
  );
  tearDown(() => auth.dispose());

  testWidgets('shows the signed-in email', (tester) async {
    await tester.pumpApp(const ProfileScreen(), authRepository: auth);

    expect(find.text('Signed in as alice@example.com'), findsOneWidget);
  });

  testWidgets('signs out', (tester) async {
    await tester.pumpApp(const ProfileScreen(), authRepository: auth);

    await tester.tap(find.text('Sign out'));
    await tester.pump();

    expect(auth.calls, ['signOut']);
  });

  testWidgets('does not delete the account when cancelled', (tester) async {
    await tester.pumpApp(const ProfileScreen(), authRepository: auth);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete account?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(auth.calls, isEmpty);
  });

  testWidgets('deletes the account after confirmation', (tester) async {
    await tester.pumpApp(const ProfileScreen(), authRepository: auth);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete permanently'));
    await tester.pumpAndSettle();

    expect(auth.calls, ['deleteAccount']);
  });

  testWidgets('shows an error when deletion fails', (tester) async {
    auth.deleteAccountResult = const Error(
      AuthFailure(AuthFailureReason.network),
    );
    await tester.pumpApp(const ProfileScreen(), authRepository: auth);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete permanently'));
    await tester.pumpAndSettle();

    expect(
      find.text('No connection. Please check your internet and try again.'),
      findsOneWidget,
    );
  });
}
