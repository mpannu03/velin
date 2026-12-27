import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class CompressPdfMobileLayout extends StatelessWidget {
  const CompressPdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final CompressPdfViewModel viewModel;
  final CompressPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const MobileLayoutPlaceholder();
  }
}
