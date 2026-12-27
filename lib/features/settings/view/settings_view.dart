import 'package:material_ui/material_ui.dart';
import 'package:velin/features/settings/settings.dart';
import 'package:velin/shared/widgets/widgets.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final SettingsViewModel viewModel;
  final SettingsActions actions;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: SettingsDesktopLayout(viewModel: viewModel, actions: actions),
      mobilePortrait: const SettingsMobileLayout(),
    );
  }
}
