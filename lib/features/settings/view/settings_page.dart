import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/settings/bloc/bloc.dart';
import 'package:velin/features/settings/view/settings_actions.dart';
import 'package:velin/features/settings/view/settings_view.dart';
import 'package:velin/features/settings/view/settings_view_model.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/widgets/widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SettingsCubit>(),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) => SettingsView(
          viewModel: SettingsViewModel.fromState(state),
          actions: SettingsActions.of(
            context.read<SettingsCubit>(),
            confirmClear: () => _confirmClear(context),
          ),
        ),
      ),
    );
  }

  static Future<bool> _confirmClear(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showResultDialog<bool>(
      context: context,
      title: l10n.settingsClearRecentsTitle,
      content: Text(l10n.settingsClearRecentsMessage),
      submitText: l10n.settingsClearRecentsAction,
      onSubmit: (_) => true,
    );
    return confirmed ?? false;
  }
}
