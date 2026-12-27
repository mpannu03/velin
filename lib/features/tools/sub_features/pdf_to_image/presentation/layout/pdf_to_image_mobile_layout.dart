import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class PdfToImageMobileLayout extends StatelessWidget {
  const PdfToImageMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final PdfToImageViewModel viewModel;
  final PdfToImageActions actions;

  @override
  Widget build(BuildContext context) {
    return const MobileLayoutPlaceholder();
  }
}
