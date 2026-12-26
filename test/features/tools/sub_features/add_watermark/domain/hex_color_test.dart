import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/sub_features/add_watermark/domain/domain.dart';

void main() {
  test('isHexColor accepts six hex digits, with or without #', () {
    for (final value in ['#FF6B00', 'ff6b00', '  #808080 ']) {
      expect(isHexColor(value), isTrue, reason: value);
    }
  });

  test('isHexColor rejects anything else', () {
    for (final value in ['', '#', '#FFF', '#GG0000', '#FF6B0000', 'red']) {
      expect(isHexColor(value), isFalse, reason: value);
    }
  });

  test('normalizeHexColor returns six upper-case digits', () {
    expect(normalizeHexColor(' #ff6b00 '), 'FF6B00');
    expect(normalizeHexColor('FF6B00'), 'FF6B00');
  });
}
