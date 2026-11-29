import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/bloc/bloc.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/features/document_workspace/widgets/panel/panel.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/widgets/widgets.dart';

class DocumentWorkspacePanel extends StatelessWidget {
  const DocumentWorkspacePanel({
    super.key,
    required this.panel,
    required this.searchState,
    required this.onTextSearch,
    required this.onClearSearch,
    required this.onTextSearchResultSelected,
    required this.bookmarks,
    required this.onBookmarkSelected,
    required this.annotations,
    required this.onAnnotationSelected,
    required this.dictionaryState,
    required this.onDictionaryLookup,
    required this.onClearDictionary,
    required this.onClose,
  });

  final WorkspacePanel panel;

  final SearchState searchState;
  final void Function(String text, bool caseInsensitive) onTextSearch;
  final VoidCallback onClearSearch;
  final ValueChanged<TextSearchResult> onTextSearchResultSelected;

  final List<Bookmark> bookmarks;
  final ValueChanged<Bookmark> onBookmarkSelected;

  final List<Annotation> annotations;
  final ValueChanged<Annotation> onAnnotationSelected;

  final DictionaryState dictionaryState;
  final ValueChanged<String> onDictionaryLookup;
  final VoidCallback onClearDictionary;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return PanelShell(
      title: panel.label(context),
      trailing: ToolbarIconButton(
        icon: Icons.close,
        tooltip: context.l10n.panelClose,
        onPressed: onClose,
      ),
      child: panelBody,
    );
  }

  Widget get panelBody => switch (panel) {
    WorkspacePanel.comments => CommentPanel(
      annotations: annotations,
      onAnnotationSelected: onAnnotationSelected,
    ),
    WorkspacePanel.bookmarks => BookmarkPanel(
      bookmarks: bookmarks,
      onBookmarkSelected: onBookmarkSelected,
    ),
    WorkspacePanel.search => SearchPanel(
      onTextSearch: onTextSearch,
      onClearSearch: onClearSearch,
      onTextSearchResultSelected: onTextSearchResultSelected,
      results: searchState.results,
      currentIndex: searchState.currentIndex,
      isLoading: searchState.isLoading,
    ),
    WorkspacePanel.dictionary => DictionaryPanel(
      dictionaryState: dictionaryState,
      onLookup: onDictionaryLookup,
      onClear: onClearDictionary,
    ),
  };
}
