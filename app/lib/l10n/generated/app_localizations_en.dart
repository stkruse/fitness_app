// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SKai Fit';

  @override
  String get navPlans => 'Plans';

  @override
  String get navProgress => 'Progress';

  @override
  String get navProfile => 'Profile';

  @override
  String get plansEmptyTitle => 'No plans yet';

  @override
  String get plansEmptyBody => 'Your training plans will appear here.';

  @override
  String get progressEmptyTitle => 'No workouts yet';

  @override
  String get progressEmptyBody =>
      'Your training history and records will appear here.';

  @override
  String get profileTitle => 'Profile';

  @override
  String profileBody(String email) {
    return 'Signed in as $email';
  }

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Repeat password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInSubtitle => 'Sign in to continue your training.';

  @override
  String get signInButton => 'Sign in';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get noAccountPrompt => 'No account yet?';

  @override
  String get createAccountLink => 'Create account';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signUpSubtitle => 'Plan your workouts and track your progress.';

  @override
  String get signUpButton => 'Create account';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get signInLink => 'Sign in';

  @override
  String get confirmEmailTitle => 'Check your inbox';

  @override
  String confirmEmailBody(String email) {
    return 'We sent an email to $email. Open the link in it to confirm your address, then sign in. If the email contains a code, you can enter it here instead.';
  }

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we will send you a code to choose a new password.';

  @override
  String get sendResetLinkButton => 'Send code';

  @override
  String get resetLinkSentTitle => 'Check your inbox';

  @override
  String resetLinkSentBody(String email) {
    return 'If an account exists for $email, you will receive an email shortly. Open the link in it on your phone, or enter the code from the email here if it contains one.';
  }

  @override
  String get resetPasswordTitle => 'Choose a new password';

  @override
  String get resetPasswordButton => 'Save password';

  @override
  String get passwordUpdated => 'Your password has been changed.';

  @override
  String get signOutButton => 'Sign out';

  @override
  String get deleteAccountButton => 'Delete account';

  @override
  String get deleteAccountDialogTitle => 'Delete account?';

  @override
  String get deleteAccountDialogBody =>
      'Your account, plans and training history will be deleted permanently. This cannot be undone.';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get cancel => 'Cancel';

  @override
  String get emailEmptyError => 'Please enter your email.';

  @override
  String get emailInvalidError => 'Please enter a valid email.';

  @override
  String get passwordEmptyError => 'Please enter a password.';

  @override
  String passwordTooShortError(int minLength) {
    return 'Use at least $minLength characters.';
  }

  @override
  String get passwordMismatchError => 'The passwords do not match.';

  @override
  String get authErrorInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Please confirm your email first. Check your inbox.';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'An account with this email already exists.';

  @override
  String get authErrorWeakPassword =>
      'This password is too weak or has appeared in a data breach. Please choose another.';

  @override
  String get authErrorSamePassword =>
      'The new password must differ from the old one.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get authErrorNetwork =>
      'No connection. Please check your internet and try again.';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get codeLabel => 'Code from the email';

  @override
  String get confirmCodeButton => 'Confirm';

  @override
  String get continueButton => 'Continue';

  @override
  String get resendCodeButton => 'Send email again';

  @override
  String get codeResent => 'We sent you a new email.';

  @override
  String get codeEmptyError => 'Please enter the code.';

  @override
  String get codeInvalidError => 'The code consists of 6 to 10 digits.';

  @override
  String get authErrorInvalidCode =>
      'This code is wrong or has expired. Request a new email if needed.';

  @override
  String get alreadyConfirmedLink => 'Confirmed via the link? Sign in';
}
