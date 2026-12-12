import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

class DecryptPdfMobileLayout extends StatelessWidget {
  const DecryptPdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final DecryptPdfViewModel viewModel;
  final DecryptPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const Text('Mobile Layout');
  }
}
