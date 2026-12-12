import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Encrypt PDF screen.
class EncryptPdfActions extends ToolActions {
  const EncryptPdfActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onUserPasswordChanged,
    required this.onOwnerPasswordChanged,
    required this.onLevelChanged,
    required this.onPermissionsChanged,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onProtect,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory EncryptPdfActions.of(
    EncryptPdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return EncryptPdfActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onUserPasswordChanged: cubit.updateUserPassword,
      onOwnerPasswordChanged: cubit.updateOwnerPassword,
      onLevelChanged: cubit.changeLevel,
      onPermissionsChanged: cubit.changePermissions,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onProtect: cubit.protect,
    );
  }

  final VoidCallback onPickFile;
  final ValueChanged<String> onUserPasswordChanged;
  final ValueChanged<String> onOwnerPasswordChanged;
  final ValueChanged<EncryptPdfEncryptionLevel> onLevelChanged;
  final ValueChanged<EncryptPdfPermissionPreset> onPermissionsChanged;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onProtect;
}
