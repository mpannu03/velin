import 'package:material_ui/material_ui.dart';

/// Velin's palette: quiet, ink-tinted neutrals for every surface and text
/// role, and a single blue accent kept for primary actions, selection and
/// focus. Colours without a Material role are in `AppPalette`.
///
/// Material's seeded schemes tint every surface with the seed hue; these
/// overrides keep surfaces quiet so the accent stands out where it is used.
abstract final class AppColors {
  static const velinSeedColor = Color(0xFF4C6EF5);

  static ColorScheme scheme(Brightness brightness) {
    final seeded = ColorScheme.fromSeed(
      seedColor: velinSeedColor,
      brightness: brightness,
    );
    return switch (brightness) {
      Brightness.light => seeded.copyWith(
        primary: const Color(0xFF3B5BDB),
        onPrimary: const Color(0xFFFFFFFF),
        primaryContainer: const Color(0xFFE6EBFF),
        onPrimaryContainer: const Color(0xFF2A3F9E),
        secondary: const Color(0xFF575D78),
        onSecondary: const Color(0xFFFFFFFF),
        secondaryContainer: const Color(0xFFE6E9F1),
        onSecondaryContainer: const Color(0xFF14172B),
        tertiary: const Color(0xFF575D78),
        onTertiary: const Color(0xFFFFFFFF),
        tertiaryContainer: const Color(0xFFE6E9F1),
        onTertiaryContainer: const Color(0xFF14172B),
        surface: const Color(0xFFFFFFFF),
        onSurface: const Color(0xFF14172B),
        onSurfaceVariant: const Color(0xFF575D78),
        surfaceDim: const Color(0xFFDDE0EA),
        surfaceBright: const Color(0xFFFFFFFF),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: const Color(0xFFF6F7FA),
        surfaceContainer: const Color(0xFFEDEFF5),
        surfaceContainerHigh: const Color(0xFFE6E9F1),
        surfaceContainerHighest: const Color(0xFFDDE0EA),
        outline: const Color(0xFFC9CEDC),
        outlineVariant: const Color(0xFFDDE0EA),
        inverseSurface: const Color(0xFF1C2147),
        onInverseSurface: const Color(0xFFECEEF8),
        inversePrimary: const Color(0xFF91A7FF),
        shadow: const Color(0xFF000000),
        scrim: const Color(0xFF000000),
        surfaceTint: Colors.transparent,
      ),
      Brightness.dark => seeded.copyWith(
        primary: const Color(0xFF8DA2FF),
        onPrimary: const Color(0xFF0E1433),
        primaryContainer: const Color(0xFF28325F),
        onPrimaryContainer: const Color(0xFFC9D4FF),
        secondary: const Color(0xFFA3A9C4),
        onSecondary: const Color(0xFF171A2A),
        secondaryContainer: const Color(0xFF2E334B),
        onSecondaryContainer: const Color(0xFFECEEF8),
        tertiary: const Color(0xFFA3A9C4),
        onTertiary: const Color(0xFF171A2A),
        tertiaryContainer: const Color(0xFF2E334B),
        onTertiaryContainer: const Color(0xFFECEEF8),
        surface: const Color(0xFF171A2A),
        onSurface: const Color(0xFFECEEF8),
        onSurfaceVariant: const Color(0xFFA3A9C4),
        surfaceDim: const Color(0xFF10121F),
        surfaceBright: const Color(0xFF2E334B),
        surfaceContainerLowest: const Color(0xFF10121F),
        surfaceContainerLow: const Color(0xFF1B1F31),
        surfaceContainer: const Color(0xFF1F2336),
        surfaceContainerHigh: const Color(0xFF262A40),
        surfaceContainerHighest: const Color(0xFF2E334B),
        outline: const Color(0xFF434964),
        outlineVariant: const Color(0xFF2B2F46),
        inverseSurface: const Color(0xFFECEEF8),
        onInverseSurface: const Color(0xFF171A2A),
        inversePrimary: const Color(0xFF3B5BDB),
        shadow: const Color(0xFF000000),
        scrim: const Color(0xFF000000),
        surfaceTint: Colors.transparent,
      ),
    };
  }
}
