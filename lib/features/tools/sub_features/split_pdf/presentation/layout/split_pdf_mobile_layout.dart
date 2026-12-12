import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

class SplitPdfMobileLayout extends StatelessWidget {
  const SplitPdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final SplitPdfViewModel viewModel;
  final SplitPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const Text('Mobile Layout');
  }
}
