import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Decrypt PDF screen.
class DecryptPdfActions extends ToolActions {
  const DecryptPdfActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onPasswordChanged,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onUnlock,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory DecryptPdfActions.of(
    DecryptPdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return DecryptPdfActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onPasswordChanged: cubit.updatePassword,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onUnlock: cubit.unlock,
    );
  }

  final VoidCallback onPickFile;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onUnlock;
}
