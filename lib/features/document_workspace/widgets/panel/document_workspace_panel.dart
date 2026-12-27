import 'package:material_ui/material_ui.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/features/document_workspace/view/document_workspace_actions.dart';
import 'package:velin/features/document_workspace/view/document_workspace_view_model.dart';
import 'package:velin/features/document_workspace/widgets/panel/panel.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/widgets/widgets.dart';

/// The one side panel of the reader, showing the selected [panel].
class DocumentWorkspacePanel extends StatelessWidget {
  const DocumentWorkspacePanel({
    super.key,
    required this.panel,
    required this.viewModel,
    required this.actions,
  });

  final WorkspacePanel panel;
  final DocumentWorkspaceViewModel viewModel;
  final DocumentWorkspaceActions actions;

  @override
  Widget build(BuildContext context) {
    return PanelShell(
      title: switch (panel) {
        WorkspacePanel.tools => context.l10n.panelToolsTitle,
        _ => panel.label(context),
      },
      trailing: ToolbarIconButton(
        icon: Icons.close,
        tooltip: context.l10n.panelClose,
        onPressed: actions.onPanelClosed,
      ),
      child: _buildBody(),
    );
  }

  Widget _buildBody() => switch (panel) {
    WorkspacePanel.comments => CommentPanel(
      annotations: viewModel.annotations,
      onAnnotationSelected: actions.onAnnotationSelected,
    ),
    WorkspacePanel.bookmarks => BookmarkPanel(
      bookmarks: viewModel.bookmarks,
      currentPage: viewModel.currentPage,
      onBookmarkSelected: actions.onBookmarkSelected,
    ),
    WorkspacePanel.search => SearchPanel(
      searchState: viewModel.searchState,
      onTextSearch: actions.onTextSearch,
      onClearSearch: actions.onClearSearch,
      onTextSearchResultSelected: actions.onTextSearchResultSelected,
    ),
    WorkspacePanel.dictionary => DictionaryPanel(
      dictionaryState: viewModel.dictionaryState,
      onLookup: actions.onDictionaryLookup,
      onClear: actions.onClearDictionary,
    ),
    WorkspacePanel.tools => ToolsPanel(onToolSelected: actions.onToolSelected),
  };
}
