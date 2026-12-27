import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

void main() {
  group('DocumentWorkspaceViewModel.fromState', () {
    const capabilities = DocumentEngineCapabilities(search: true);

    test('copies what the workspace shows from the state', () {
      const state = DocumentWorkspaceLoaded(
        currentPage: 3,
        pageCount: 10,
        currentZoom: 1.5,
        selectedTool: WorkspaceTool.dictionary,
        selectedPanel: WorkspacePanel.search,
        searchState: SearchState(query: 'velin'),
      );

      expect(
        DocumentWorkspaceViewModel.fromState(
          state,
          capabilities: capabilities,
          dictionaryState: const DictionaryState(query: 'word'),
        ),
        const DocumentWorkspaceViewModel(
          currentPage: 3,
          pageCount: 10,
          currentZoom: 1.5,
          selectedTool: WorkspaceTool.dictionary,
          selectedPanel: WorkspacePanel.search,
          capabilities: capabilities,
          searchState: SearchState(query: 'velin'),
          bookmarks: [],
          annotations: [],
          dictionaryState: DictionaryState(query: 'word'),
        ),
      );
    });

    test('a different page gives a different view model', () {
      DocumentWorkspaceViewModel onPage(int page) {
        return DocumentWorkspaceViewModel.fromState(
          DocumentWorkspaceLoaded(
            currentPage: page,
            pageCount: 10,
            currentZoom: 1,
          ),
          capabilities: capabilities,
          dictionaryState: const DictionaryState(),
        );
      }

      expect(onPage(1), onPage(1));
      expect(onPage(1), isNot(onPage(2)));
    });
  });
}
