import 'package:fitness_app/app/router/app_routes.dart';
import 'package:fitness_app/app/router/auth_redirect.dart';
import 'package:fitness_app/features/auth/application/auth_status_provider.dart';
import 'package:fitness_app/features/auth/presentation/forgot_password_screen.dart';
import 'package:fitness_app/features/auth/presentation/reset_password_screen.dart';
import 'package:fitness_app/features/auth/presentation/sign_in_screen.dart';
import 'package:fitness_app/features/auth/presentation/sign_up_screen.dart';
import 'package:fitness_app/features/plans/presentation/plans_screen.dart';
import 'package:fitness_app/features/profile/presentation/profile_screen.dart';
import 'package:fitness_app/features/progress/presentation/progress_screen.dart';
import 'package:fitness_app/features/shell/presentation/app_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// The app's router. Redirects depend on the auth status.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Re-runs the redirect whenever the auth status changes.
  final authStatus = ValueNotifier(ref.read(authStatusProvider));
  ref
    ..listen(authStatusProvider, (_, next) => authStatus.value = next)
    ..onDispose(authStatus.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.plans,
    refreshListenable: authStatus,
    redirect: (context, state) =>
        authRedirect(authStatus.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.plans,
                builder: (context, state) => const PlansScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
