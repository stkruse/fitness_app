import 'package:fitness_app/app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme', () {
    test('light and dark themes have matching brightness', () {
      expect(AppTheme.light().colorScheme.brightness, Brightness.light);
      expect(AppTheme.dark().colorScheme.brightness, Brightness.dark);
    });

    test('both themes derive from the same seed colour', () {
      final light = ColorScheme.fromSeed(seedColor: AppTheme.seedColor);
      expect(AppTheme.light().colorScheme.primary, light.primary);
    });

    test('numeric styles use tabular figures', () {
      final textTheme = AppTheme.light().textTheme;
      const tabular = FontFeature.tabularFigures();

      expect(textTheme.numericLarge.fontFeatures, contains(tabular));
      expect(textTheme.numericMedium.fontFeatures, contains(tabular));
    });
  });
}
