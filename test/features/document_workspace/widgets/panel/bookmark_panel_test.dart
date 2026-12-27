import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('currentBookmark', () {
    const section = Bookmark(id: '2.1', title: 'Section', page: 6);
    const part = Bookmark(
      id: '2',
      title: 'Part',
      page: 4,
      children: [
        Bookmark(id: '2.0', title: 'Opening', page: 4),
        section,
      ],
    );
    const bookmarks = [
      Bookmark(id: '1', title: 'Introduction', page: 2),
      part,
      Bookmark(id: '3', title: 'Appendix', page: 9),
    ];

    test('is the last one starting on or before the page', () {
      expect(currentBookmark(bookmarks, 8), section);
      expect(currentBookmark(bookmarks, 9)?.id, '3');
    });

    test('is the first of several on the same page', () {
      expect(currentBookmark(bookmarks, 5), part);
    });

    test('is none before the first bookmark or without a page', () {
      expect(currentBookmark(bookmarks, 1), isNull);
      expect(currentBookmark(bookmarks, null), isNull);
    });
  });

  group('BookmarkPanel', () {
    testWidgets('shows empty state when there are no bookmarks', (
      tester,
    ) async {
      await pumpApp(
        tester,
        BookmarkPanel(bookmarks: const [], onBookmarkSelected: (_) {}),
      );

      expect(find.text('No bookmarks'), findsOneWidget);
    });

    testWidgets('displays bookmark titles', (tester) async {
      final bookmarks = [
        const Bookmark(id: '1', title: 'Introduction', page: 1),
        const Bookmark(id: '2', title: 'Chapter 1', page: 2),
      ];

      await pumpApp(
        tester,
        BookmarkPanel(bookmarks: bookmarks, onBookmarkSelected: (_) {}),
      );

      expect(find.text('Introduction'), findsOneWidget);
      expect(find.text('Chapter 1'), findsOneWidget);
    });

    testWidgets('calls callback when a bookmark is selected', (tester) async {
      const bookmark = Bookmark(id: '3', title: 'Introduction', page: 3);

      Bookmark? selectedBookmark;

      await pumpApp(
        tester,
        BookmarkPanel(
          bookmarks: const [bookmark],
          onBookmarkSelected: (value) => selectedBookmark = value,
        ),
      );

      await tester.tap(find.text('Introduction'));

      expect(selectedBookmark, same(bookmark));
    });

    testWidgets('expands and collapses child bookmarks', (tester) async {
      final bookmarks = [
        const Bookmark(
          id: '1',
          title: 'Chapter 1',
          page: 2,
          children: [Bookmark(id: '1.1', title: 'Section 1.1', page: 2)],
        ),
      ];

      await pumpApp(
        tester,
        BookmarkPanel(bookmarks: bookmarks, onBookmarkSelected: (_) {}),
      );

      expect(find.text('Section 1.1').hitTestable(), findsNothing);

      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pumpAndSettle();

      expect(find.text('Section 1.1'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.expand_less));
      await tester.pumpAndSettle();

      expect(find.text('Section 1.1').hitTestable(), findsNothing);
    });

    testWidgets('selects a nested bookmark', (tester) async {
      const child = Bookmark(id: '1.1', title: 'Section 1.1', page: 2);

      final bookmarks = [
        const Bookmark(id: '1', title: 'Chapter 1', page: 2, children: [child]),
      ];

      Bookmark? selectedBookmark;

      await pumpApp(
        tester,
        BookmarkPanel(
          bookmarks: bookmarks,
          onBookmarkSelected: (value) => selectedBookmark = value,
        ),
      );

      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Section 1.1'));

      expect(selectedBookmark, same(child));
    });
  });
}
