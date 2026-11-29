import 'package:material_ui/material_ui.dart';
import 'package:velin/features/reader/layout/layout.dart';
import 'package:velin/features/reader/view/reader_view_model.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ReaderView extends StatelessWidget {
  const ReaderView({required this.viewModel, super.key});

  final ReaderViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: ReaderDesktopLayout(viewModel: viewModel),
      mobilePortrait: ReaderMobileLayout(viewModel: viewModel),
    );
  }
}
