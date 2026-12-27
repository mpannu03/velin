import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/merge_pdf.dart';

void main() {
  group('MergePdfToolInput', () {
    test('has expected default values', () {
      const input = MergePdfToolInput(filePath: '/documents/one.pdf');

      expect(input.filePath, '/documents/one.pdf');
      expect(input.pageSelection, isNull);
    });

    test('supports page selection', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );

      expect(input.filePath, '/documents/one.pdf');
      expect(input.pageSelection, '1-5');
    });

    test('copyWith updates page selection', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );

      final result = input.copyWith(pageSelection: '2,4,6');

      expect(
        result,
        const MergePdfToolInput(
          filePath: '/documents/one.pdf',
          pageSelection: '2,4,6',
        ),
      );
    });

    test('copyWith preserves page selection when omitted', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );

      final result = input.copyWith();

      expect(result, input);
    });

    test('copyWith preserves file path', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );

      final result = input.copyWith(pageSelection: '2');

      expect(result.filePath, input.filePath);
    });

    test('is equal when values are equal', () {
      const first = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );
      const second = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('is not equal when file path differs', () {
      const first = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );
      const second = MergePdfToolInput(
        filePath: '/documents/two.pdf',
        pageSelection: '1-5',
      );

      expect(first, isNot(second));
    });

    test('is not equal when page selection differs', () {
      const first = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );
      const second = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '2-6',
      );

      expect(first, isNot(second));
    });

    test('is not equal when one page selection is null', () {
      const first = MergePdfToolInput(filePath: '/documents/one.pdf');
      const second = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );

      expect(first, isNot(second));
    });
  });

  group('MergePdfMapper', () {
    test('maps file path to File when no selection is provided', () {
      const input = MergePdfToolInput(filePath: '/documents/one.pdf');

      final result = input.toPdfInput();

      expect(result.file.path, '/documents/one.pdf');
      expect(result.selection, isNull);
    });

    test('maps file path to File when selection is empty', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '',
      );

      final result = input.toPdfInput();

      expect(result.file.path, '/documents/one.pdf');
      expect(result.selection, isNull);
    });

    test('maps file path to File when selection is whitespace', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '   ',
      );

      final result = input.toPdfInput();

      expect(result.file.path, '/documents/one.pdf');
      expect(result.selection, isNull);
    });

    test('parses a valid page selection', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5',
      );

      final result = input.toPdfInput();

      expect(result.file.path, '/documents/one.pdf');
      expect(result.selection, isNotNull);
    });

    test('trims page selection before parsing', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: ' 1-5 ',
      );

      final result = input.toPdfInput();

      expect(result.file.path, '/documents/one.pdf');
      expect(result.selection, isNotNull);
    });

    test('supports complex page selection syntax', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: '1-5, 8, odd, last-2',
      );

      final result = input.toPdfInput();

      expect(result.file.path, '/documents/one.pdf');
      expect(result.selection, isNotNull);
    });

    test('throws PageSelectionError for invalid selection', () {
      const input = MergePdfToolInput(
        filePath: '/documents/one.pdf',
        pageSelection: 'invalid',
      );

      expect(input.toPdfInput, throwsA(isA<PageSelectionError>()));
    });
  });

  group('MergePdfToolInput pages', () {
    const counted = MergePdfToolInput(filePath: '/a.pdf', pageCount: 5);

    test('are unknown until the file has been opened', () {
      const input = MergePdfToolInput(filePath: '/a.pdf');

      expect(input.pages, isNull);
      expect(input.selectionText, '');
      expect(input.hasInvalidSelection, isFalse);
      expect(input.isLeftOut, isFalse);
      expect(input.togglePage(1), input);
    });

    test('are all kept and spelled out by default', () {
      expect(counted.pages, [1, 2, 3, 4, 5]);
      expect(counted.selectionText, '1-5');
    });

    test('follow the text', () {
      expect(counted.withSelectionText('2, last').pages, [2, 5]);
    });

    test('that the file does not have are invalid', () {
      final input = counted.withSelectionText('9');

      expect(input.pages, isNull);
      expect(input.hasInvalidSelection, isTrue);
      expect(input.toPdfInput, throwsA(isA<PageSelectionError>()));
    });

    test('an empty text keeps none, or all while the count is unknown', () {
      expect(counted.withSelectionText('').isLeftOut, isTrue);
      expect(
        const MergePdfToolInput(filePath: '/a.pdf')
            .withSelectionText(' ')
            .pageSelection,
        isNull,
      );
    });

    test('toggling leaves a page out and takes it back at its place', () {
      final without = counted.togglePage(3);
      expect(without.selectionText, '1-2, 4-5');
      expect(without.togglePage(3).selectionText, '1-5');
    });

    test('toggling keeps an order the user typed', () {
      final reversed = counted.withSelectionText('5-1');

      expect(reversed.togglePage(3).selectionText, '5-4, 2-1');
    });

    test('toggling out the last kept page leaves the file out', () {
      expect(counted.withSelectionText('2').togglePage(2).isLeftOut, isTrue);
    });
  });
}
