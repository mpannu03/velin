import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

import '../../../../helpers/helpers.dart';

void main() {
  const viewModel = DocumentWorkspaceViewModel(
    currentPage: 1,
    pageCount: 1,
    currentZoom: 1,
    selectedPanel: null,
    capabilities: DocumentEngineCapabilities(),
    searchState: SearchState(),
    bookmarks: [],
    annotations: [],
    dictionaryState: DictionaryState(),
  );

  final actions = DocumentWorkspaceActions(
    zoomIn: () {},
    zoomOut: () {},
    fitWidth: () {},
    fitPage: () {},
    previousPage: () {},
    nextPage: () {},
    onGotoPage: (_) {},
    onToolSelected: (_) {},
    onPanelSelected: (_) {},
    onPanelClosed: () {},
    onTextSearch: (_, _) {},
    onClearSearch: () {},
    onTextSearchResultSelected: (_) {},
    onBookmarkSelected: (_) {},
    onAnnotationSelected: (_) {},
    onDictionaryLookup: (_) {},
    onClearDictionary: () {},
  );

  for (final (panel, type) in [
    (WorkspacePanel.comments, CommentPanel),
    (WorkspacePanel.bookmarks, BookmarkPanel),
    (WorkspacePanel.search, SearchPanel),
    (WorkspacePanel.dictionary, DictionaryPanel),
    (WorkspacePanel.tools, ToolsPanel),
  ]) {
    testWidgets('shows the ${panel.name} panel', (tester) async {
      await pumpApp(
        tester,
        DocumentWorkspacePanel(
          panel: panel,
          viewModel: viewModel,
          actions: actions,
        ),
      );

      expect(find.byType(type), findsOneWidget);
    });
  }
}
