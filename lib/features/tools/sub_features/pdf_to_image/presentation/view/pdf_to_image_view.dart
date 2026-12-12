import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class PdfToImageView extends StatelessWidget {
  const PdfToImageView({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final PdfToImageViewModel viewModel;
  final PdfToImageActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: PdfToImageDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: PdfToImageMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
