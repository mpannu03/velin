import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/platform/platform.dart';

void main() {
  group('appPlatformOf', () {
    test('Android and iOS are mobile', () {
      expect(appPlatformOf(TargetPlatform.android), AppPlatform.mobile);
      expect(appPlatformOf(TargetPlatform.iOS), AppPlatform.mobile);
    });

    test('Windows, macOS, Linux and Fuchsia are desktop', () {
      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        expect(
          appPlatformOf(platform),
          AppPlatform.desktop,
          reason: '$platform',
        );
      }
    });
  });

  test('appPlatform follows the target platform', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    expect(appPlatform, AppPlatform.desktop);
  });
}
