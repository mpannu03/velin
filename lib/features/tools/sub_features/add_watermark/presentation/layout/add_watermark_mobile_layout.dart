import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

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
    return const Text('Mobile Layout');
  }
}
