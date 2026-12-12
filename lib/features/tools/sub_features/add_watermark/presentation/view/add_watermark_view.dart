import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class AddWatermarkView extends StatelessWidget {
  const AddWatermarkView({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final AddWatermarkViewModel viewModel;
  final AddWatermarkActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: AddWatermarkDesktopLayout(
        viewModel: viewModel,
        actions: actions,
      ),
      mobilePortrait: AddWatermarkMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
