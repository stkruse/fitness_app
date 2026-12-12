import 'package:fitness_app/app/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the app's light and dark themes from a single accent colour.
abstract final class AppTheme {
  /// The only accent colour. Everything else is derived or neutral.
  static const Color seedColor = Color(0xFF0E7C66);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.large),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(kMinTouchTarget * 2, kMinTouchTarget),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.medium),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: AppRadii.medium,
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.primaryContainer,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.primaryContainer,
      ),
    );
  }
}

/// Text styles for numbers such as weights, reps and timers.
extension NumericTextStyles on TextTheme {
  /// Large numbers with fixed-width digits, so values do not jump while
  /// a timer counts down.
  TextStyle get numericLarge => (displayMedium ?? const TextStyle()).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
    fontWeight: FontWeight.w600,
  );

  /// Medium-sized numbers with fixed-width digits.
  TextStyle get numericMedium => (headlineSmall ?? const TextStyle()).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
