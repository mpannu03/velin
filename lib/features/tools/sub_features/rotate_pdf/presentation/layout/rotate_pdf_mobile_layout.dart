import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class RotatePdfMobileLayout extends StatelessWidget {
  const RotatePdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final RotatePdfViewModel viewModel;
  final RotatePdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const MobileLayoutPlaceholder();
  }
}
