import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class CompressPdfView extends StatelessWidget {
  const CompressPdfView({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final CompressPdfViewModel viewModel;
  final CompressPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: CompressPdfDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: CompressPdfMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
