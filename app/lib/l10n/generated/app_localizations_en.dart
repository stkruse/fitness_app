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
  String get profileBody => 'Account settings will appear here.';
}
