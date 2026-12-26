import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/add_watermark/presentation/widgets/watermark_color.dart';

void main() {
  test('colorFromHex parses an opaque color, with or without #', () {
    expect(colorFromHex('#FF6B00'), const Color(0xFFFF6B00));
    expect(colorFromHex(' ff6b00 '), const Color(0xFFFF6B00));
  });

  test('colorFromHex is transparent for an invalid value', () {
    expect(colorFromHex('#FFF'), Colors.transparent);
    expect(colorFromHex('nope'), Colors.transparent);
  });

  test('contrastColorFromHex is black on light and white on dark', () {
    expect(contrastColorFromHex('#FFFFFF'), Colors.black);
    expect(contrastColorFromHex('#FFD400'), Colors.black);
    expect(contrastColorFromHex('#000000'), Colors.white);
    expect(contrastColorFromHex('#1C7ED6'), Colors.white);
  });
}
