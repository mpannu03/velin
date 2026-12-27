import 'package:material_ui/material_ui.dart';

/// Desktop text sizes, in the platform's own font.
///
/// Material's defaults are drawn for phones: larger, and with extra letter
/// spacing that looks loose at desktop sizes. Styles left out here keep
/// Material's values; colours come from the theme.
abstract final class AppTypography {
  static const desktop = TextTheme(
    // The current book on Home.
    displaySmall: TextStyle(
      fontSize: 42,
      height: 1.05,
      letterSpacing: -0.8,
      fontWeight: FontWeight.w700,
    ),
    // Page titles.
    headlineMedium: TextStyle(
      fontSize: 34,
      height: 1.1,
      letterSpacing: -0.6,
      fontWeight: FontWeight.w700,
    ),
    // Section titles.
    titleLarge: TextStyle(
      fontSize: 20,
      height: 1.3,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w700,
    ),
    // Names of files and tools.
    titleMedium: TextStyle(
      fontSize: 16,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    // Text fields and list rows.
    bodyLarge: TextStyle(fontSize: 14, letterSpacing: 0),
    bodyMedium: TextStyle(fontSize: 14, letterSpacing: 0),
    bodySmall: TextStyle(fontSize: 13, letterSpacing: 0),
    // Buttons.
    labelLarge: TextStyle(
      fontSize: 14,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(fontSize: 13, letterSpacing: 0),
    labelSmall: TextStyle(fontSize: 12, letterSpacing: 0),
  );
}
