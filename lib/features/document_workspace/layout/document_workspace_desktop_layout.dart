import 'package:material_ui/material_ui.dart';

import 'package:velin/features/document_workspace/view/view.dart';
import 'package:velin/features/document_workspace/widgets/widgets.dart';

/// Toolbar on top; the page fills the rest, with the selected panel docked
/// on the right behind a hairline.
class DocumentWorkspaceDesktopLayout extends StatelessWidget {
  const DocumentWorkspaceDesktopLayout({
    required this.viewModel,
    required this.actions,
    required this.documentViewer,
    super.key,
  });

  final DocumentWorkspaceViewModel viewModel;
  final DocumentWorkspaceActions actions;
  final Widget documentViewer;

  @override
  Widget build(BuildContext context) {
    final selectedPanel = viewModel.selectedPanel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DocumentWorkspaceToolbar(viewModel: viewModel, actions: actions),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DocumentWorkspaceViewport(
                  documentViewer: documentViewer,
                ),
              ),
              if (selectedPanel != null) ...[
                const VerticalDivider(width: 1),
                DocumentWorkspacePanel(
                  panel: selectedPanel,
                  onClose: actions.onPanelClosed,
                  onTextSearch: actions.onTextSearch,
                  onClearSearch: actions.onClearSearch,
                  onTextSearchResultSelected:
                      actions.onTextSearchResultSelected,
                  searchState: viewModel.searchState,
                  bookmarks: viewModel.bookmarks,
                  onBookmarkSelected: actions.onBookmarkSelected,
                  annotations: viewModel.annotations,
                  onAnnotationSelected: actions.onAnnotationSelected,
                  dictionaryState: viewModel.dictionaryState,
                  onDictionaryLookup: actions.onDictionaryLookup,
                  onClearDictionary: actions.onClearDictionary,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
