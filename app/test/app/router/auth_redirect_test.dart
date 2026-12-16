import 'package:fitness_app/app/router/app_routes.dart';
import 'package:fitness_app/app/router/auth_redirect.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  const signedOut = SignedOut();
  const signedIn = SignedIn(testUser);
  const recovery = PasswordRecovery(testUser);

  final cases = <(AuthStatus, String, String?)>[
    (signedOut, AppRoutes.plans, AppRoutes.signIn),
    (signedOut, AppRoutes.profile, AppRoutes.signIn),
    (signedOut, AppRoutes.resetPassword, AppRoutes.signIn),
    (signedOut, AppRoutes.signIn, null),
    (signedOut, AppRoutes.signUp, null),
    (signedOut, AppRoutes.forgotPassword, null),
    (signedIn, AppRoutes.plans, null),
    (signedIn, AppRoutes.progress, null),
    (signedIn, AppRoutes.signIn, AppRoutes.plans),
    (signedIn, AppRoutes.signUp, AppRoutes.plans),
    (signedIn, AppRoutes.resetPassword, AppRoutes.plans),
    (recovery, AppRoutes.plans, AppRoutes.resetPassword),
    (recovery, AppRoutes.signIn, AppRoutes.resetPassword),
    (recovery, AppRoutes.resetPassword, null),
  ];

  for (final (status, location, expected) in cases) {
    test(
      '${status.runtimeType} at $location goes to ${expected ?? 'same'}',
      () {
        expect(authRedirect(status, location), expected);
      },
    );
  }
}
