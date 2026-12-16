/// Paths of all top-level routes. Use these instead of string literals.
abstract final class AppRoutes {
  static const plans = '/plans';
  static const progress = '/progress';
  static const profile = '/profile';

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';

  /// Routes that are reachable without being signed in.
  static const Set<String> signedOutRoutes = {signIn, signUp, forgotPassword};
}
