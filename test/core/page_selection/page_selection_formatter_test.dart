import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/page_selection/page_selection.dart';

void main() {
  group('formatPageSelection', () {
    for (final (pages, text) in [
      (<int>[], ''),
      ([4], '4'),
      ([1, 2, 3], '1-3'),
      ([1, 2, 3, 7, 9, 10], '1-3, 7, 9-10'),
      ([5, 4, 3], '5-3'),
      ([2, 2, 1], '2, 2-1'),
      ([1, 3, 5], '1, 3, 5'),
    ]) {
      test('writes $pages as "$text"', () {
        expect(formatPageSelection(pages), text);
      });
    }

    test('reads back as the same pages', () {
      const pages = [3, 1, 2, 3, 9, 8, 7, 5];

      final parsed = const PageSelectionParser().parse(
        formatPageSelection(pages),
      );

      expect(parsed.resolve(10), pages);
    });
  });
}
