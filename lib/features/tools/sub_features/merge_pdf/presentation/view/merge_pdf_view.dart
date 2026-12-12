import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class MergePdfView extends StatelessWidget {
  const MergePdfView({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final MergePdfViewModel viewModel;
  final MergePdfActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: MergePdfDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: MergePdfMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
