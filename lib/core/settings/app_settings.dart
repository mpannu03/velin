import 'package:equatable/equatable.dart';

/// Which look the app uses.
///
/// The names are saved in the settings file: never rename one.
enum ThemePreference { system, light, dark }

/// How large a document's pages are when it opens.
///
/// The names are saved in the settings file: never rename one.
enum OpeningZoom {
  /// As wide as the window, up to a width that is comfortable to read.
  comfortable,

  /// As wide as the window, however wide that is.
  fitWidth,

  /// The first page fits in the window.
  wholePage,
}

/// The user's choices about how Velin looks and behaves.
class AppSettings extends Equatable {
  const AppSettings({
    this.theme = ThemePreference.system,
    this.openingZoom = OpeningZoom.comfortable,
    this.rememberRecents = true,
  });

  final ThemePreference theme;
  final OpeningZoom openingZoom;

  /// Whether opening and reading a document is recorded, for the list on
  /// Home and to reopen it at the same page. Turning it off keeps what was
  /// recorded before.
  final bool rememberRecents;

  AppSettings copyWith({
    ThemePreference? theme,
    OpeningZoom? openingZoom,
    bool? rememberRecents,
  }) {
    return AppSettings(
      theme: theme ?? this.theme,
      openingZoom: openingZoom ?? this.openingZoom,
      rememberRecents: rememberRecents ?? this.rememberRecents,
    );
  }

  @override
  List<Object?> get props => [theme, openingZoom, rememberRecents];
}
