import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/bloc/bloc.dart';

/// What the user can do on the settings screen.
class SettingsActions {
  const SettingsActions({
    required this.onThemeChanged,
    required this.onOpeningZoomChanged,
    required this.onRememberRecentsChanged,
    required this.onClearRecents,
  });

  /// The actions of [cubit]. Clearing goes ahead only when [confirmClear]
  /// resolves to true.
  factory SettingsActions.of(
    SettingsCubit cubit, {
    required Future<bool> Function() confirmClear,
  }) {
    return SettingsActions(
      onThemeChanged: (theme) => unawaited(cubit.setTheme(theme)),
      onOpeningZoomChanged: (zoom) => unawaited(cubit.setOpeningZoom(zoom)),
      onRememberRecentsChanged: (remember) =>
          unawaited(cubit.setRememberRecents(remember: remember)),
      onClearRecents: () async {
        if (await confirmClear()) await cubit.clearRecents();
      },
    );
  }

  final ValueChanged<ThemePreference> onThemeChanged;
  final ValueChanged<OpeningZoom> onOpeningZoomChanged;
  final ValueChanged<bool> onRememberRecentsChanged;
  final VoidCallback onClearRecents;
}
