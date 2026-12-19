import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/capabilities/capabilities.dart';

void main() {
  group('Bookmark', () {
    Bookmark build({int childPage = 5}) => Bookmark(
      id: '2',
      title: 'Results',
      page: 4,
      children: [Bookmark(id: '2.1', title: 'Revenue', page: childPage)],
    );

    test('equals a bookmark with the same values and children', () {
      // Separate instances, not identical ones.
      expect(build(), build());
      expect(build().hashCode, build().hashCode);
    });

    test('differs when a value or a child differs', () {
      expect(
        build(),
        isNot(const Bookmark(id: '2', title: 'Results', page: 4)),
      );
      expect(build(), isNot(build(childPage: 6)));
    });
  });
}
