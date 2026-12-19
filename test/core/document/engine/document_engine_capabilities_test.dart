import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/engine.dart';

/// Builds a new instance each call: two `const` values with the same
/// fields would be one object and prove nothing about equality.
DocumentEngineCapabilities _capabilities({
  bool textSelection = false,
  bool search = false,
  bool comments = false,
  bool bookmarks = false,
}) {
  return DocumentEngineCapabilities(
    textSelection: textSelection,
    search: search,
    comments: comments,
    bookmarks: bookmarks,
  );
}

void main() {
  group('DocumentEngineCapabilities', () {
    test('equals capabilities with the same flags', () {
      expect(_capabilities(search: true), _capabilities(search: true));
      expect(
        _capabilities(search: true).hashCode,
        _capabilities(search: true).hashCode,
      );
    });

    test('differs when any flag differs', () {
      final none = _capabilities();

      expect(none, isNot(_capabilities(textSelection: true)));
      expect(none, isNot(_capabilities(search: true)));
      expect(none, isNot(_capabilities(comments: true)));
      expect(none, isNot(_capabilities(bookmarks: true)));
    });
  });
}
