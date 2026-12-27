import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/settings/settings.dart';

void main() {
  group('AppSettings', () {
    test('by default behaves as Velin did before it had settings', () {
      const settings = AppSettings();

      expect(settings.theme, ThemePreference.system);
      expect(settings.openingZoom, OpeningZoom.comfortable);
      expect(settings.rememberRecents, isTrue);
    });

    test('copyWith changes only what it is given', () {
      const settings = AppSettings(
        theme: ThemePreference.dark,
        openingZoom: OpeningZoom.wholePage,
        rememberRecents: false,
      );

      expect(settings.copyWith(), settings);
      expect(
        settings.copyWith(theme: ThemePreference.light),
        const AppSettings(
          theme: ThemePreference.light,
          openingZoom: OpeningZoom.wholePage,
          rememberRecents: false,
        ),
      );
    });

    // The names are in users' settings files.
    test('the stored names stay the same', () {
      expect(ThemePreference.values.map((v) => v.name), [
        'system',
        'light',
        'dark',
      ]);
      expect(OpeningZoom.values.map((v) => v.name), [
        'comfortable',
        'fitWidth',
        'wholePage',
      ]);
    });
  });
}
