import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Split PDF screen.
class SplitPdfActions extends ToolActions {
  const SplitPdfActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onModeChanged,
    required this.onPageCountChanged,
    required this.onAddSelection,
    required this.onSelectionChanged,
    required this.onRemoveSelection,
    required this.onChooseOutputFolder,
    required this.onSplit,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory SplitPdfActions.of(
    SplitPdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return SplitPdfActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onModeChanged: cubit.changeMode,
      onPageCountChanged: cubit.updatePageCount,
      onAddSelection: cubit.addSelection,
      onSelectionChanged: cubit.updateSelection,
      onRemoveSelection: cubit.removeSelection,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onSplit: cubit.split,
    );
  }

  final VoidCallback onPickFile;
  final ValueChanged<SplitPdfMode> onModeChanged;
  final ValueChanged<String> onPageCountChanged;
  final VoidCallback onAddSelection;
  final void Function(int index, String value) onSelectionChanged;
  final ValueChanged<int> onRemoveSelection;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onSplit;
}
