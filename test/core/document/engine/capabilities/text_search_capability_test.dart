import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/capabilities/capabilities.dart';

/// Builds a new instance each call: two `const` values with the same
/// fields would be one object and prove nothing about equality.
TextSearchResult _result({
  int index = 0,
  int pageNumber = 2,
  String text = 'revenue',
}) {
  return TextSearchResult(index: index, pageNumber: pageNumber, text: text);
}

void main() {
  group('TextSearchResult', () {
    test('equals a result with the same values', () {
      expect(_result(), _result());
      expect(_result().hashCode, _result().hashCode);
    });

    test('differs when any value differs', () {
      expect(_result(), isNot(_result(index: 1)));
      expect(_result(), isNot(_result(pageNumber: 3)));
      expect(_result(), isNot(_result(text: 'profit')));
    });
  });
}
