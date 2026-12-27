import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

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
    return const MobileLayoutPlaceholder();
  }
}
