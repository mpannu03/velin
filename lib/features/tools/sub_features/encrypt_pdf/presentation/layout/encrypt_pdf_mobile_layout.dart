import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

class EncryptPdfMobileLayout extends StatelessWidget {
  const EncryptPdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final EncryptPdfViewModel viewModel;
  final EncryptPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const Text('Mobile Layout');
  }
}
