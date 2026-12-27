import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ExtractPdfMobileLayout extends StatelessWidget {
  const ExtractPdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final ExtractPdfViewModel viewModel;
  final ExtractPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const MobileLayoutPlaceholder();
  }
}
