import 'package:material_ui/material_ui.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/shared/widgets/widgets.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.viewModel, required this.actions});

  final HomeViewModel viewModel;
  final HomeActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: HomeDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: const HomeMobileLayout(),
    );
  }
}
