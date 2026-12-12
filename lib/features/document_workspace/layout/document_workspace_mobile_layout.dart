import 'package:material_ui/material_ui.dart';

import 'package:velin/features/document_workspace/view/view.dart';

class DocumentWorkspaceMobileLayout extends StatelessWidget {
  const DocumentWorkspaceMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final DocumentWorkspaceViewModel viewModel;
  final DocumentWorkspaceActions actions;

  @override
  Widget build(BuildContext context) {
    return const Text('Mobile Layout');
  }
}
