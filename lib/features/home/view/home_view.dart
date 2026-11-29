import 'package:material_ui/material_ui.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/shared/widgets/widgets.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: HomeDesktopLayout(viewModel: viewModel),
      mobilePortrait: const HomeMobileLayout(),
    );
  }
}
