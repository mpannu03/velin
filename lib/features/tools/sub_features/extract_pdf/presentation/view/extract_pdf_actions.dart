import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Extract PDF screen.
class ExtractPdfActions extends ToolActions {
  const ExtractPdfActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onSelectionChanged,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onExtract,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory ExtractPdfActions.of(
    ExtractPdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return ExtractPdfActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onSelectionChanged: cubit.updateSelection,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onExtract: cubit.extract,
    );
  }

  final VoidCallback onPickFile;
  final ValueChanged<String> onSelectionChanged;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onExtract;
}
