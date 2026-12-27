import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/theme/theme.dart';

double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('AppPalette', () {
    for (final (name, palette, theme) in [
      ('light', AppPalette.light, AppTheme.light),
      ('dark', AppPalette.dark, AppTheme.dark),
    ]) {
      test('is part of the $name theme', () {
        expect(theme().extension<AppPalette>(), same(palette));
      });

      test('$name text is readable on its background', () {
        for (final (text, background) in [
          (palette.onFrame, palette.frame),
          (palette.onFrameSelected, palette.frameSelected),
          (palette.onMarker, palette.marker),
        ]) {
          expect(_contrast(text, background), greaterThanOrEqualTo(4.5));
        }
      });
    }

    test('lerp goes from one palette to the other', () {
      final (light, dark) = (AppPalette.light, AppPalette.dark);

      expect(light.lerp(dark, 0).frame, light.frame);
      expect(light.lerp(dark, 1).frame, dark.frame);
      expect(light.lerp(null, 0.5), same(light));
    });

    test('copyWith changes only what is given', () {
      final copy = AppPalette.light.copyWith(desk: Colors.black);

      expect(copy.desk, Colors.black);
      expect(copy.marker, AppPalette.light.marker);
    });

    testWidgets('falls back to the brightness without the extension', (
      tester,
    ) async {
      late AppPalette palette;
      await tester.pumpWidget(
        Theme(
          data: ThemeData(brightness: Brightness.dark),
          child: Builder(
            builder: (context) {
              palette = AppPalette.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(palette, same(AppPalette.dark));
    });
  });
}
