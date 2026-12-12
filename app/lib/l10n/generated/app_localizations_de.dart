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
  String get profileBody => 'Hier erscheinen deine Kontoeinstellungen.';
}
