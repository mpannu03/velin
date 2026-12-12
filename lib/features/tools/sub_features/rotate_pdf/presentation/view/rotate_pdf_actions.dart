import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Rotate PDF screen.
class RotatePdfActions extends ToolActions {
  const RotatePdfActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onDirectionChanged,
    required this.onScopeChanged,
    required this.onSelectionChanged,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onRotate,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory RotatePdfActions.of(
    RotatePdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return RotatePdfActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onDirectionChanged: cubit.changeDirection,
      onScopeChanged: cubit.changeScope,
      onSelectionChanged: cubit.updateSelection,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onRotate: cubit.rotate,
    );
  }

  final VoidCallback onPickFile;
  final ValueChanged<RotatePdfDirection> onDirectionChanged;
  final ValueChanged<RotatePdfPageScope> onScopeChanged;
  final ValueChanged<String> onSelectionChanged;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onRotate;
}
