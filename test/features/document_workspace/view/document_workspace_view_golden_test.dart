import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/services/dictionary/dictionary.dart';
import 'package:velin/shared/theme/theme.dart';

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

const _searchState = SearchState(
  query: 'collins',
  currentIndex: 1,
  results: [
    TextSearchResult(
      index: 0,
      pageNumber: 3,
      text: 'Mr. Collins was not a sensible man',
    ),
    TextSearchResult(
      index: 1,
      pageNumber: 5,
      text: 'Mr. Collins made his declaration in form.',
    ),
  ],
);

const _dictionaryState = DictionaryState(
  query: 'solicit',
  result: DictionaryEntry(
    word: 'solicit',
    languages: [
      DictionaryLanguage(
        code: 'en',
        name: 'English',
        partsOfSpeech: [
          DictionaryPartOfSpeech(
            name: 'Verb',
            definitions: [
              DictionaryDefinition(
                definition: 'To persistently endeavor to obtain an object.',
                examples: [],
              ),
              DictionaryDefinition(
                definition: 'To ask earnestly.',
                examples: ['May I solicit your help?'],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
);

const _annotations = [
  Annotation(
    id: '1',
    pageNumber: 5,
    subject: 'Highlight',
    content: 'Compare with the first chapter.',
    title: 'Ada',
  ),
  Annotation(id: '2', pageNumber: 7, subject: 'Underline'),
];

DocumentWorkspaceViewModel _viewModel({WorkspacePanel? selectedPanel}) {
  return DocumentWorkspaceViewModel(
    currentPage: 5,
    pageCount: 10,
    currentZoom: 1.25,
    selectedPanel: selectedPanel,
    capabilities: const DocumentEngineCapabilities(
      search: true,
      bookmarks: true,
      comments: true,
    ),
    searchState: _searchState,
    bookmarks: _bookmarks,
    annotations: _annotations,
    dictionaryState: _dictionaryState,
  );
}

/// The toolbar's middle group is centred, and its width includes text with
/// fractional widths: Linux rounds the centre 1px differently from Windows,
/// so the whole group shifts by a pixel (282 pixels, 0.028%, measured on
/// CI). 0.05% absorbs that shift; anything larger still fails.
const _ciDiffThreshold = 0.0005;

/// Stands in for the engine's page viewer, which needs pdfium: a blank page
/// on the desk.
class _DocumentViewer extends StatelessWidget {
  const _DocumentViewer();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.of(context).desk,
      child: const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Center(
          child: AspectRatio(
            aspectRatio: 0.75,
            child: ColoredBox(color: Color(0xFFFFFFFF)),
          ),
        ),
      ),
    );
  }
}

void main() {
  viewGoldenTest(
    'document workspace without a panel',
    fileName: 'document_workspace',
    builder: () => DocumentWorkspaceView(
      viewModel: _viewModel(),
      actions: _actions,
      documentViewer: const _DocumentViewer(),
    ),
    ciDiffThreshold: _ciDiffThreshold,
  );

  for (final panel in WorkspacePanel.values) {
    viewGoldenTest(
      'document workspace with the ${panel.name} panel',
      fileName: 'document_workspace_${panel.name}',
      builder: () => DocumentWorkspaceView(
        viewModel: _viewModel(selectedPanel: panel),
        actions: _actions,
        documentViewer: const _DocumentViewer(),
      ),
      ciDiffThreshold: _ciDiffThreshold,
    );
  }

  // The page next to the side rail in the smallest window (720px wide).
  viewGoldenTest(
    'document workspace in a small window',
    fileName: 'document_workspace_small',
    size: const Size(656, 600),
    builder: () => DocumentWorkspaceView(
      viewModel: _viewModel(),
      actions: _actions,
      documentViewer: const _DocumentViewer(),
    ),
    ciDiffThreshold: _ciDiffThreshold,
  );
}
