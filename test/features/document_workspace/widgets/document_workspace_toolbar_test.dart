import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

import '../../../helpers/helpers.dart';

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

const _viewModel = DocumentWorkspaceViewModel(
  currentPage: 5,
  pageCount: 10,
  currentZoom: 1.25,
  selectedTool: WorkspaceTool.select,
  selectedPanel: null,
  capabilities: DocumentEngineCapabilities(),
  searchState: SearchState(),
  bookmarks: [],
  annotations: [],
  dictionaryState: DictionaryState(),
);

void main() {
  Future<Size> zoomLabelSize(WidgetTester tester, double textScale) async {
    await pumpApp(
      tester,
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: DocumentWorkspaceToolbar(
          viewModel: _viewModel,
          actions: _actions,
        ),
      ),
    );
    return tester.getSize(find.text('125%'));
  }

  testWidgets('the zoom label keeps to one line and scales with the text', (
    tester,
  ) async {
    final normal = await zoomLabelSize(tester, 1);
    final large = await zoomLabelSize(tester, 1.5);

    expect(normal.width, 48);
    expect(large.width, 72);
    // A second line would make it more than 1.5 times as tall.
    expect(large.height, closeTo(normal.height * 1.5, 1));
    expect(large.height, lessThan(DocumentWorkspaceToolbar.height));
  });
}
