import 'package:material_ui/material_ui.dart';
import 'package:velin/features/reader/layout/layout.dart';
import 'package:velin/features/reader/view/reader_actions.dart';
import 'package:velin/features/reader/view/reader_view_model.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ReaderView extends StatelessWidget {
  const ReaderView({required this.viewModel, required this.actions, super.key});

  final ReaderViewModel viewModel;
  final ReaderActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: ReaderDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: ReaderMobileLayout(
        viewModel: viewModel,
        actions: actions,
      ),
    );
  }
}
