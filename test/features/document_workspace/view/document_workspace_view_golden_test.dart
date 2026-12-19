import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

import '../../../helpers/golden.dart';

final _actions = DocumentWorkspaceActions(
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

final _bookmarks = [
  const Bookmark(id: '1', title: 'Introduction', page: 1),
  const Bookmark(
    id: '2',
    title: 'Results',
    page: 4,
    children: [Bookmark(id: '2.1', title: 'Revenue', page: 5)],
  ),
  const Bookmark(id: '3', title: 'Appendix', page: 9),
];

DocumentWorkspaceViewModel _viewModel({WorkspacePanel? selectedPanel}) {
  return DocumentWorkspaceViewModel(
    currentPage: 5,
    pageCount: 10,
    currentZoom: 1.25,
    selectedTool: WorkspaceTool.select,
    selectedPanel: selectedPanel,
    capabilities: const DocumentEngineCapabilities(
      search: true,
      bookmarks: true,
    ),
    searchState: const SearchState(),
    bookmarks: _bookmarks,
    annotations: const [],
    dictionaryState: const DictionaryState(),
  );
}

/// The toolbar's middle group is centred, and its width includes text with
/// fractional widths: Linux rounds the centre 1px differently from Windows,
/// so the whole group shifts by a pixel (282 pixels, 0.028%, measured on
/// CI). 0.05% absorbs that shift; anything larger still fails.
const _ciDiffThreshold = 0.0005;

/// Stands in for the engine's page viewer, which needs pdfium.
const _documentViewer = ColoredBox(color: Color(0xFF9E9E9E));

void main() {
  viewGoldenTest(
    'document workspace without a panel',
    fileName: 'document_workspace',
    builder: () => DocumentWorkspaceView(
      viewModel: _viewModel(),
      actions: _actions,
      documentViewer: _documentViewer,
    ),
    ciDiffThreshold: _ciDiffThreshold,
  );

  viewGoldenTest(
    'document workspace with the bookmarks panel',
    fileName: 'document_workspace_bookmarks',
    builder: () => DocumentWorkspaceView(
      viewModel: _viewModel(selectedPanel: WorkspacePanel.bookmarks),
      actions: _actions,
      documentViewer: _documentViewer,
    ),
    ciDiffThreshold: _ciDiffThreshold,
  );
}
