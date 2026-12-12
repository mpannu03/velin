import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ExtractPdfView extends StatelessWidget {
  const ExtractPdfView({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final ExtractPdfViewModel viewModel;
  final ExtractPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: ExtractPdfDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: ExtractPdfMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
