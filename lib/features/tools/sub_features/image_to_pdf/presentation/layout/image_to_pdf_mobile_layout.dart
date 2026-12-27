import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ImageToPdfMobileLayout extends StatelessWidget {
  const ImageToPdfMobileLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final ImageToPdfViewModel viewModel;
  final ImageToPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return const MobileLayoutPlaceholder();
  }
}
