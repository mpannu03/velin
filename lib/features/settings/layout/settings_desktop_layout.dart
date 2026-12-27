import 'package:material_ui/material_ui.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/view/settings_actions.dart';
import 'package:velin/features/settings/view/settings_view_model.dart';
import 'package:velin/features/settings/widgets/widgets.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// Settings on desktop: one column of sections. A change applies at once,
/// so there is nothing to save.
class SettingsDesktopLayout extends StatelessWidget {
  const SettingsDesktopLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final SettingsViewModel viewModel;
  final SettingsActions actions;

  /// Keeps each control near the text it belongs to on wide windows.
  static const _maxWidth = 820.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = viewModel.settings;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl + AppSpacing.md,
        vertical: AppSpacing.xxl + AppSpacing.sm,
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xxl,
            children: [
              Text(
                l10n.navigationSettings,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SettingsSection(
                title: l10n.settingsAppearance,
                children: [
                  SettingRow(
                    title: l10n.settingsTheme,
                    description: l10n.settingsThemeDescription,
                    control: ChoiceButtons<ThemePreference>(
                      selected: settings.theme,
                      onChanged: actions.onThemeChanged,
                      labels: {
                        ThemePreference.system: l10n.settingsThemeSystem,
                        ThemePreference.light: l10n.settingsThemeLight,
                        ThemePreference.dark: l10n.settingsThemeDark,
                      },
                    ),
                  ),
                ],
              ),
              SettingsSection(
                title: l10n.settingsReading,
                children: [
                  SettingRow(
                    title: l10n.settingsOpeningZoom,
                    description: switch (settings.openingZoom) {
                      OpeningZoom.comfortable =>
                        l10n.settingsZoomComfortableDescription,
                      OpeningZoom.fitWidth =>
                        l10n.settingsZoomFitWidthDescription,
                      OpeningZoom.wholePage =>
                        l10n.settingsZoomWholePageDescription,
                    },
                    control: ChoiceButtons<OpeningZoom>(
                      selected: settings.openingZoom,
                      onChanged: actions.onOpeningZoomChanged,
                      labels: {
                        OpeningZoom.comfortable: l10n.settingsZoomComfortable,
                        OpeningZoom.fitWidth: l10n.settingsZoomFitWidth,
                        OpeningZoom.wholePage: l10n.settingsZoomWholePage,
                      },
                    ),
                  ),
                ],
              ),
              SettingsSection(
                title: l10n.settingsPrivacy,
                children: [
                  MergeSemantics(
                    child: SettingRow(
                      title: l10n.settingsRememberRecents,
                      description: settings.rememberRecents
                          ? l10n.settingsRememberRecentsDescription
                          : l10n.settingsRememberRecentsOffDescription,
                      control: Switch(
                        value: settings.rememberRecents,
                        onChanged: actions.onRememberRecentsChanged,
                      ),
                    ),
                  ),
                  SettingRow(
                    title: l10n.settingsClearRecents,
                    description: l10n.settingsClearRecentsDescription,
                    control: OutlinedButton(
                      onPressed: viewModel.isClearingRecents
                          ? null
                          : actions.onClearRecents,
                      child: Text(l10n.settingsClearRecentsButton),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
