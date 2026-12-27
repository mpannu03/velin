import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/data/settings/settings_json.dart';

void main() {
  group('settingsFromJson', () {
    test('an empty file gives the defaults', () {
      expect(settingsFromJson(const {}), const AppSettings());
    });

    test('an invalid value resets only that setting', () {
      expect(
        settingsFromJson(const {
          'theme': 7,
          'openingZoom': 'fitWidth',
          'rememberRecents': 'no',
        }),
        const AppSettings(openingZoom: OpeningZoom.fitWidth),
      );
    });
  });

  group('settingsToJson', () {
    test('writes the version and every setting, and reads back the same', () {
      const settings = AppSettings(
        theme: ThemePreference.dark,
        openingZoom: OpeningZoom.wholePage,
        rememberRecents: false,
      );

      final json = settingsToJson(settings, json: const {});

      expect(json, {
        'version': 1,
        'theme': 'dark',
        'openingZoom': 'wholePage',
        'rememberRecents': false,
      });
      expect(settingsFromJson(json), settings);
    });

    test('keeps what a newer Velin wrote', () {
      const newer = {
        'version': 2,
        'theme': 'sepia',
        'openingZoom': 'fitWidth',
        'rememberRecents': true,
        'language': 'pa',
      };

      final json = settingsToJson(
        settingsFromJson(newer).copyWith(rememberRecents: false),
        json: newer,
      );

      expect(json, {...newer, 'rememberRecents': false});
    });

    test('replaces an unknown value once the user picks another', () {
      final json = settingsToJson(
        const AppSettings(theme: ThemePreference.dark),
        json: const {'theme': 'sepia'},
      );

      expect(json['theme'], 'dark');
    });
  });
}
