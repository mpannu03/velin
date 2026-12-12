import 'package:material_ui/material_ui.dart';
import 'package:velin/features/document_workspace/layout/layout.dart';
import 'package:velin/features/document_workspace/view/document_workspace_actions.dart';
import 'package:velin/features/document_workspace/view/document_workspace_view_model.dart';
import 'package:velin/shared/widgets/widgets.dart';

class DocumentWorkspaceView extends StatelessWidget {
  const DocumentWorkspaceView({
    required this.viewModel,
    required this.actions,
    required this.documentViewer,
    super.key,
  });

  final DocumentWorkspaceViewModel viewModel;
  final DocumentWorkspaceActions actions;

  /// The engine's page viewer, kept by the page across rebuilds.
  final Widget documentViewer;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: DocumentWorkspaceDesktopLayout(
        viewModel: viewModel,
        actions: actions,
        documentViewer: documentViewer,
      ),
      mobilePortrait: DocumentWorkspaceMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
