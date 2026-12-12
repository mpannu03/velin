import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Compress PDF screen.
class CompressPdfActions extends ToolActions {
  const CompressPdfActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onQualityChanged,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onCompress,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory CompressPdfActions.of(
    CompressPdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return CompressPdfActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onQualityChanged: cubit.changeQuality,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onCompress: cubit.compress,
    );
  }

  final VoidCallback onPickFile;
  final ValueChanged<int> onQualityChanged;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onCompress;
}
