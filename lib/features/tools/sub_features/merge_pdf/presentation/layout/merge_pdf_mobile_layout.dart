import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

class MergePdfMobileLayout extends StatelessWidget {
  const MergePdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final MergePdfViewModel viewModel;
  final MergePdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const Text('Mobile Layout');
  }
}
