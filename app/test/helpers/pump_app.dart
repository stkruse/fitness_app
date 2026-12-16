import 'package:fitness_app/app/fitness_app.dart';
import 'package:fitness_app/app/theme/app_theme.dart';
import 'package:fitness_app/features/auth/data/auth_providers.dart';
import 'package:fitness_app/features/auth/domain/auth_repository.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension PumpApp on WidgetTester {
  /// Pumps [widget] inside a themed, localized [MaterialApp].
  ///
  /// Pass [authRepository] for widgets that use auth providers.
  Future<void> pumpApp(
    Widget widget, {
    Locale locale = const Locale('en'),
    AuthRepository? authRepository,
  }) {
    return pumpWidget(
      ProviderScope(
        overrides: [
          if (authRepository != null)
            authRepositoryProvider.overrideWithValue(authRepository),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: widget,
        ),
      ),
    );
  }

  /// Pumps the whole app with routing, backed by [authRepository].
  Future<void> pumpFitnessApp(AuthRepository authRepository) async {
    await pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(authRepository)],
        child: const FitnessApp(),
      ),
    );
    await pumpAndSettle();
  }

  /// Sets the logical screen size for the rest of the test.
  void setScreenSize(Size size) {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  }
}
