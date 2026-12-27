import 'package:material_ui/material_ui.dart';

/// Velin's colours that Material's [ColorScheme] has no role for.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.frame,
    required this.onFrame,
    required this.frameLogo,
    required this.frameSelected,
    required this.onFrameSelected,
    required this.desk,
    required this.marker,
    required this.onMarker,
    required this.markerEdge,
  });

  /// The window frame around the content: title bar and side rail.
  final Color frame;

  /// Text and icons on [frame].
  final Color onFrame;

  /// The app logo on [frame].
  final Color frameLogo;

  /// The selected section in the side rail.
  final Color frameSelected;

  /// Text and icons on [frameSelected], and hovered ones on [frame].
  final Color onFrameSelected;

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
    frame: Color(0xFF1C2147),
    onFrame: Color(0xFFC3C9EC),
    frameLogo: Color(0xFF91A7FF),
    frameSelected: Color(0xFF3B4585),
    onFrameSelected: Color(0xFFFFFFFF),
    desk: Color(0xFFEDEFF5),
    marker: Color(0xFFFFD43B),
    onMarker: Color(0xFF14172B),
    markerEdge: Color(0xFF14172B),
  );

  static const dark = AppPalette(
    frame: Color(0xFF0B0D1A),
    onFrame: Color(0xFFC3C9EC),
    frameLogo: Color(0xFF91A7FF),
    frameSelected: Color(0xFF2C335C),
    onFrameSelected: Color(0xFFFFFFFF),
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
    Color? frame,
    Color? onFrame,
    Color? frameLogo,
    Color? frameSelected,
    Color? onFrameSelected,
    Color? desk,
    Color? marker,
    Color? onMarker,
    Color? markerEdge,
  }) {
    return AppPalette(
      frame: frame ?? this.frame,
      onFrame: onFrame ?? this.onFrame,
      frameLogo: frameLogo ?? this.frameLogo,
      frameSelected: frameSelected ?? this.frameSelected,
      onFrameSelected: onFrameSelected ?? this.onFrameSelected,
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
      frame: Color.lerp(frame, other.frame, t)!,
      onFrame: Color.lerp(onFrame, other.onFrame, t)!,
      frameLogo: Color.lerp(frameLogo, other.frameLogo, t)!,
      frameSelected: Color.lerp(frameSelected, other.frameSelected, t)!,
      onFrameSelected: Color.lerp(onFrameSelected, other.onFrameSelected, t)!,
      desk: Color.lerp(desk, other.desk, t)!,
      marker: Color.lerp(marker, other.marker, t)!,
      onMarker: Color.lerp(onMarker, other.onMarker, t)!,
      markerEdge: Color.lerp(markerEdge, other.markerEdge, t)!,
    );
  }
}
