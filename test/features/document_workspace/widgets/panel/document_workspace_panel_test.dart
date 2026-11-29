import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('DocumentWorkspacePanel', () {
    testWidgets('renders comments panel', (tester) async {
      await pumpApp(
        tester,
        DocumentWorkspacePanel(
          panel: WorkspacePanel.comments,
          searchState: const SearchState(),
          onTextSearch: (_, _) {},
          onClearSearch: () {},
          onTextSearchResultSelected: (_) {},
          bookmarks: const [],
          onBookmarkSelected: (_) {},
          annotations: const [],
          onAnnotationSelected: (_) {},
          dictionaryState: const DictionaryState(),
          onDictionaryLookup: (_) {},
          onClearDictionary: () {},
          onClose: () {},
        ),
      );

      expect(find.byType(CommentPanel), findsOneWidget);
    });

    testWidgets('renders bookmarks panel', (tester) async {
      await pumpApp(
        tester,
        DocumentWorkspacePanel(
          panel: WorkspacePanel.bookmarks,
          searchState: const SearchState(),
          onTextSearch: (_, _) {},
          onClearSearch: () {},
          onTextSearchResultSelected: (_) {},
          bookmarks: const [],
          onBookmarkSelected: (_) {},
          annotations: const [],
          onAnnotationSelected: (_) {},
          dictionaryState: const DictionaryState(),
          onDictionaryLookup: (_) {},
          onClearDictionary: () {},
          onClose: () {},
        ),
      );

      expect(find.byType(BookmarkPanel), findsOneWidget);
    });

    testWidgets('renders search panel', (tester) async {
      await pumpApp(
        tester,
        DocumentWorkspacePanel(
          panel: WorkspacePanel.search,
          searchState: const SearchState(),
          onTextSearch: (_, _) {},
          onClearSearch: () {},
          onTextSearchResultSelected: (_) {},
          bookmarks: const [],
          onBookmarkSelected: (_) {},
          annotations: const [],
          onAnnotationSelected: (_) {},
          dictionaryState: const DictionaryState(),
          onDictionaryLookup: (_) {},
          onClearDictionary: () {},
          onClose: () {},
        ),
      );

      expect(find.byType(SearchPanel), findsOneWidget);
    });

    testWidgets('renders dictionary panel', (tester) async {
      await pumpApp(
        tester,
        DocumentWorkspacePanel(
          panel: WorkspacePanel.dictionary,
          searchState: const SearchState(),
          onTextSearch: (_, _) {},
          onClearSearch: () {},
          onTextSearchResultSelected: (_) {},
          bookmarks: const [],
          onBookmarkSelected: (_) {},
          annotations: const [],
          onAnnotationSelected: (_) {},
          dictionaryState: const DictionaryState(),
          onDictionaryLookup: (_) {},
          onClearDictionary: () {},
          onClose: () {},
        ),
      );

      expect(find.byType(DictionaryPanel), findsOneWidget);
    });
  });
}
