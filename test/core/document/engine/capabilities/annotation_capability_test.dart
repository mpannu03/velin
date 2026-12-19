import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/capabilities/capabilities.dart';

/// Builds a new instance each call: two `const` values with the same
/// fields would be one object and prove nothing about equality.
Annotation _annotation({int pageNumber = 3, String content = 'Check this'}) {
  return Annotation(
    id: 'a1',
    pageNumber: pageNumber,
    title: 'Ada',
    subject: 'Note',
    content: content,
    creationDate: 'D:20250314',
  );
}

void main() {
  group('Annotation', () {
    test('equals an annotation with the same values', () {
      expect(_annotation(), _annotation());
      expect(_annotation().hashCode, _annotation().hashCode);
    });

    test('differs when any value differs', () {
      expect(_annotation(), isNot(_annotation(pageNumber: 4)));
      expect(_annotation(), isNot(_annotation(content: 'Another text')));
    });
  });
}
