import 'package:material_ui/material_ui.dart';

/// Velin's colours that Material's [ColorScheme] has no role for.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.desk,
    required this.marker,
    required this.onMarker,
    required this.markerEdge,
  });

  /// The surface document pages lie on.
  final Color desk;

  /// The highlighter: "you are here". Reading progress, search matches and
  /// the looked-up word, and nothing else.
  final Color marker;

  /// Text on [marker].
  final Color onMarker;

  /// The line at the end of a [marker] stroke. The yellow alone is too close
  /// to a light background to see where it ends.
  final Color markerEdge;

  static const light = AppPalette(
    desk: Color(0xFFEDEFF5),
    marker: Color(0xFFFFD43B),
    onMarker: Color(0xFF14172B),
    markerEdge: Color(0xFF14172B),
  );

  static const dark = AppPalette(
    desk: Color(0xFF10121F),
    marker: Color(0xFFFFD43B),
    onMarker: Color(0xFF14172B),
    markerEdge: Color(0xFFECEEF8),
  );

  /// The palette of the current theme.
  static AppPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.light ? light : dark);
  }

  @override
  AppPalette copyWith({
    Color? desk,
    Color? marker,
    Color? onMarker,
    Color? markerEdge,
  }) {
    return AppPalette(
      desk: desk ?? this.desk,
      marker: marker ?? this.marker,
      onMarker: onMarker ?? this.onMarker,
      markerEdge: markerEdge ?? this.markerEdge,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      desk: Color.lerp(desk, other.desk, t)!,
      marker: Color.lerp(marker, other.marker, t)!,
      onMarker: Color.lerp(onMarker, other.onMarker, t)!,
      markerEdge: Color.lerp(markerEdge, other.markerEdge, t)!,
    );
  }
}
