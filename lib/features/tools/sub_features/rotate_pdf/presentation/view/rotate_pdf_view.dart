import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class RotatePdfView extends StatelessWidget {
  const RotatePdfView({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final RotatePdfViewModel viewModel;
  final RotatePdfActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: RotatePdfDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: RotatePdfMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
