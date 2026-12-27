import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class AddWatermarkMobileLayout extends StatelessWidget {
  const AddWatermarkMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final AddWatermarkViewModel viewModel;
  final AddWatermarkActions actions;

  @override
  Widget build(BuildContext context) {
    return const MobileLayoutPlaceholder();
  }
}
