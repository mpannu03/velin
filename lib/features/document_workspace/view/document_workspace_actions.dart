import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/bloc/bloc.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do in the workspace.
class DocumentWorkspaceActions {
  const DocumentWorkspaceActions({
    required this.zoomIn,
    required this.zoomOut,
    required this.fitWidth,
    required this.fitPage,
    required this.previousPage,
    required this.nextPage,
    required this.onGotoPage,
    required this.onToolSelected,
    required this.onPanelSelected,
    required this.onPanelClosed,
    required this.onTextSearch,
    required this.onClearSearch,
    required this.onTextSearchResultSelected,
    required this.onBookmarkSelected,
    required this.onAnnotationSelected,
    required this.onDictionaryLookup,
    required this.onClearDictionary,
  });

  /// The actions that move the view with [engine], look words up with
  /// [dictionary], open tools on [filePath] with [navigate] and send
  /// everything else to [bloc] as events.
  factory DocumentWorkspaceActions.of(
    DocumentWorkspaceBloc bloc,
    DictionaryCubit dictionary,
    DocumentEngineActions engine, {
    required ValueChanged<String> navigate,
    required String filePath,
  }) {
    return DocumentWorkspaceActions(
      zoomIn: engine.zoomIn,
      zoomOut: engine.zoomOut,
      fitWidth: engine.fitWidth,
      fitPage: engine.fitPage,
      previousPage: engine.previousPage,
      nextPage: engine.nextPage,
      onGotoPage: engine.goToPage,
      onToolSelected: (tool) => navigate(tool.routeFor(filePath)),
      onPanelSelected: (panel) {
        bloc.add(DocumentWorkspacePanelSelected(panel));
      },
      onPanelClosed: () => bloc.add(const DocumentWorkspacePanelClosed()),
      onTextSearch: (text, caseInsensitive) {
        bloc.add(DocumentWorkspaceSearch(text, caseInsensitive));
      },
      onClearSearch: () => bloc.add(const DocumentWorkspaceClearSearch()),
      onTextSearchResultSelected: (result) {
        bloc.add(DocumentWorkspaceSelectSearch(result));
      },
      onBookmarkSelected: (bookmark) {
        bloc.add(DocumentWorkspaceSelectBookmark(bookmark));
      },
      onAnnotationSelected: (annotation) {
        bloc.add(DocumentWorkspaceSelectAnnotation(annotation));
      },
      onDictionaryLookup: dictionary.lookup,
      onClearDictionary: dictionary.clear,
    );
  }

  final VoidCallback zoomIn;
  final VoidCallback zoomOut;
  final VoidCallback fitWidth;
  final VoidCallback fitPage;
  final VoidCallback previousPage;
  final VoidCallback nextPage;
  final ValueChanged<int> onGotoPage;

  final ValueChanged<ToolDefinition> onToolSelected;
  final ValueChanged<WorkspacePanel> onPanelSelected;
  final VoidCallback onPanelClosed;

  final void Function(String text, bool caseInsensitive) onTextSearch;
  final VoidCallback onClearSearch;
  final ValueChanged<TextSearchResult> onTextSearchResultSelected;

  final ValueChanged<Bookmark> onBookmarkSelected;
  final ValueChanged<Annotation> onAnnotationSelected;

  final ValueChanged<String> onDictionaryLookup;
  final VoidCallback onClearDictionary;
}
