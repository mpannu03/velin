import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class EncryptPdfView extends StatelessWidget {
  const EncryptPdfView({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final EncryptPdfViewModel viewModel;
  final EncryptPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: EncryptPdfDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: EncryptPdfMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
