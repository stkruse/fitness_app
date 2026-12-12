import 'package:material_ui/material_ui.dart';

/// Spacing scale on a 4 dp grid. Widgets use these instead of raw numbers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii used across the app.
abstract final class AppRadii {
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;

  static const BorderRadius small = BorderRadius.all(Radius.circular(s));
  static const BorderRadius medium = BorderRadius.all(Radius.circular(m));
  static const BorderRadius large = BorderRadius.all(Radius.circular(l));
}

/// Layout breakpoints in logical pixels.
abstract final class AppBreakpoints {
  /// From this width on, navigation moves from the bottom bar to a side rail.
  static const double expanded = 600;
}

/// The minimum touch target size for interactive elements.
const double kMinTouchTarget = 48;
