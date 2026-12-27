import 'package:velin/core/settings/settings.dart';

/// The version of the settings file's layout.
///
/// Adding a setting does not change it: a missing key means the default.
/// Raise it only when a key is renamed or its meaning changes, together
/// with a step that upgrades older files (docs/decisions/0004).
const settingsVersion = 1;

const _version = 'version';
const _theme = 'theme';
const _openingZoom = 'openingZoom';
const _rememberRecents = 'rememberRecents';

/// The settings in [json]. A missing or invalid value gets its default
/// without affecting the others.
AppSettings settingsFromJson(Map<String, Object?> json) {
  const defaults = AppSettings();

  return AppSettings(
    theme: ThemePreference.values.asNameMap()[json[_theme]] ?? defaults.theme,
    openingZoom:
        OpeningZoom.values.asNameMap()[json[_openingZoom]] ??
        defaults.openingZoom,
    rememberRecents: switch (json[_rememberRecents]) {
      final bool value => value,
      _ => defaults.rememberRecents,
    },
  );
}

/// [json] with [settings] put in.
///
/// Only settings that differ from what [json] already means are written, so
/// keys and values from a newer Velin survive a change made in this one.
Map<String, Object?> settingsToJson(
  AppSettings settings, {
  required Map<String, Object?> json,
}) {
  final before = _encode(settingsFromJson(json));

  return {
    _version: settingsVersion,
    ...json,
    for (final MapEntry(:key, :value) in _encode(settings).entries)
      if (!json.containsKey(key) || before[key] != value) key: value,
  };
}

Map<String, Object> _encode(AppSettings settings) => {
  _theme: settings.theme.name,
  _openingZoom: settings.openingZoom.name,
  _rememberRecents: settings.rememberRecents,
};
