import 'package:fitness_app/app/router/app_routes.dart';
import 'package:fitness_app/features/auth/domain/auth_status.dart';

/// Decides where to send the user for a given auth [status] and [location].
///
/// Returns `null` to stay on [location].
String? authRedirect(AuthStatus status, String location) => switch (status) {
  PasswordRecovery() =>
    location == AppRoutes.resetPassword ? null : AppRoutes.resetPassword,
  SignedOut() =>
    AppRoutes.signedOutRoutes.contains(location) ? null : AppRoutes.signIn,
  SignedIn() =>
    AppRoutes.signedOutRoutes.contains(location) ||
            location == AppRoutes.resetPassword
        ? AppRoutes.plans
        : null,
};
