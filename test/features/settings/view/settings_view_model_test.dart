import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/settings.dart';

void main() {
  test('SettingsViewModel.fromState copies what the screen shows', () {
    const settings = AppSettings(rememberRecents: false);

    expect(
      SettingsViewModel.fromState(
        const SettingsState(settings: settings, isClearingRecents: true),
      ),
      const SettingsViewModel(settings: settings, isClearingRecents: true),
    );
  });
}
