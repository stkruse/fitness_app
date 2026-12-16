// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'SKai Fit';

  @override
  String get navPlans => 'Pläne';

  @override
  String get navProgress => 'Fortschritt';

  @override
  String get navProfile => 'Profil';

  @override
  String get plansEmptyTitle => 'Noch keine Pläne';

  @override
  String get plansEmptyBody => 'Hier erscheinen deine Trainingspläne.';

  @override
  String get progressEmptyTitle => 'Noch keine Trainings';

  @override
  String get progressEmptyBody =>
      'Hier erscheinen deine Trainingshistorie und Bestwerte.';

  @override
  String get profileTitle => 'Profil';

  @override
  String profileBody(String email) {
    return 'Angemeldet als $email';
  }

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get newPasswordLabel => 'Neues Passwort';

  @override
  String get confirmPasswordLabel => 'Passwort wiederholen';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get signInTitle => 'Willkommen zurück';

  @override
  String get signInSubtitle => 'Melde dich an, um weiterzutrainieren.';

  @override
  String get signInButton => 'Anmelden';

  @override
  String get forgotPasswordLink => 'Passwort vergessen?';

  @override
  String get noAccountPrompt => 'Noch kein Konto?';

  @override
  String get createAccountLink => 'Konto erstellen';

  @override
  String get signUpTitle => 'Konto erstellen';

  @override
  String get signUpSubtitle =>
      'Plane deine Trainings und verfolge deinen Fortschritt.';

  @override
  String get signUpButton => 'Konto erstellen';

  @override
  String get haveAccountPrompt => 'Schon ein Konto?';

  @override
  String get signInLink => 'Anmelden';

  @override
  String get confirmEmailTitle => 'Prüfe dein Postfach';

  @override
  String confirmEmailBody(String email) {
    return 'Wir haben dir eine E-Mail an $email geschickt. Öffne den Link darin, um deine Adresse zu bestätigen, und melde dich danach an. Enthält die E-Mail einen Code, kannst du ihn stattdessen hier eingeben.';
  }

  @override
  String get backToSignIn => 'Zurück zur Anmeldung';

  @override
  String get forgotPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get forgotPasswordSubtitle =>
      'Gib deine E-Mail-Adresse ein. Wir schicken dir einen Code, mit dem du ein neues Passwort wählst.';

  @override
  String get sendResetLinkButton => 'Code senden';

  @override
  String get resetLinkSentTitle => 'Prüfe dein Postfach';

  @override
  String resetLinkSentBody(String email) {
    return 'Falls ein Konto für $email existiert, bekommst du gleich eine E-Mail. Öffne den Link darin auf deinem Handy oder gib hier den Code ein, falls die E-Mail einen enthält.';
  }

  @override
  String get resetPasswordTitle => 'Neues Passwort wählen';

  @override
  String get resetPasswordButton => 'Passwort speichern';

  @override
  String get passwordUpdated => 'Dein Passwort wurde geändert.';

  @override
  String get signOutButton => 'Abmelden';

  @override
  String get deleteAccountButton => 'Konto löschen';

  @override
  String get deleteAccountDialogTitle => 'Konto löschen?';

  @override
  String get deleteAccountDialogBody =>
      'Dein Konto, deine Pläne und deine Trainingshistorie werden endgültig gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get deleteAccountConfirm => 'Endgültig löschen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get emailEmptyError => 'Bitte gib deine E-Mail-Adresse ein.';

  @override
  String get emailInvalidError => 'Bitte gib eine gültige E-Mail-Adresse ein.';

  @override
  String get passwordEmptyError => 'Bitte gib ein Passwort ein.';

  @override
  String passwordTooShortError(int minLength) {
    return 'Mindestens $minLength Zeichen.';
  }

  @override
  String get passwordMismatchError => 'Die Passwörter stimmen nicht überein.';

  @override
  String get authErrorInvalidCredentials => 'E-Mail oder Passwort ist falsch.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Bitte bestätige zuerst deine E-Mail-Adresse. Schau in dein Postfach.';

  @override
  String get authErrorEmailAlreadyRegistered =>
      'Für diese E-Mail-Adresse gibt es schon ein Konto.';

  @override
  String get authErrorWeakPassword =>
      'Dieses Passwort ist zu schwach oder tauchte in einem Datenleck auf. Bitte wähle ein anderes.';

  @override
  String get authErrorSamePassword =>
      'Das neue Passwort muss sich vom alten unterscheiden.';

  @override
  String get authErrorRateLimited =>
      'Zu viele Versuche. Bitte warte kurz und versuche es erneut.';

  @override
  String get authErrorSessionExpired =>
      'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.';

  @override
  String get authErrorNetwork =>
      'Keine Verbindung. Bitte prüfe dein Internet und versuche es erneut.';

  @override
  String get authErrorUnknown =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get codeLabel => 'Code aus der E-Mail';

  @override
  String get confirmCodeButton => 'Bestätigen';

  @override
  String get continueButton => 'Weiter';

  @override
  String get resendCodeButton => 'E-Mail erneut senden';

  @override
  String get codeResent => 'Wir haben dir eine neue E-Mail geschickt.';

  @override
  String get codeEmptyError => 'Bitte gib den Code ein.';

  @override
  String get codeInvalidError => 'Der Code besteht aus 6 bis 10 Ziffern.';

  @override
  String get authErrorInvalidCode =>
      'Dieser Code ist falsch oder abgelaufen. Fordere bei Bedarf eine neue E-Mail an.';

  @override
  String get alreadyConfirmedLink => 'Per Link bestätigt? Zur Anmeldung';
}
