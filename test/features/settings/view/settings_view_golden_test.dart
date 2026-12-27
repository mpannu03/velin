import 'package:material_ui/material_ui.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/settings.dart';

import '../../../helpers/golden.dart';

Widget _view() => SettingsView(
  viewModel: const SettingsViewModel(settings: AppSettings()),
  actions: SettingsActions(
    onThemeChanged: (_) {},
    onOpeningZoomChanged: (_) {},
    onRememberRecentsChanged: (_) {},
    onClearRecents: () {},
  ),
);

void main() {
  viewGoldenTest('settings', fileName: 'settings', builder: _view);

  viewGoldenTest(
    'settings in a small window',
    fileName: 'settings_small',
    size: const Size(656, 600),
    builder: _view,
  );
}
