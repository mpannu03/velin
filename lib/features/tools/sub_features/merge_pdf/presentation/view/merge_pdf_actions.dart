import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/presentation/bloc/bloc.dart';
import 'package:velin/features/tools/view/tool_actions.dart';

/// What the user can do on the Merge PDF screen.
class MergePdfActions extends ToolActions {
  const MergePdfActions({
    required super.task,
    required super.onBack,
    required this.onAddFiles,
    required this.onRemoveFile,
    required this.onReorder,
    required this.onPageSelectionChanged,
    required this.onPageToggled,
    required this.onPagesCounted,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onMerge,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory MergePdfActions.of(
    MergePdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return MergePdfActions(
      task: cubit.task,
      onBack: onBack,
      onAddFiles: cubit.pickFiles,
      onRemoveFile: cubit.removeFile,
      onReorder: cubit.reorderFiles,
      onPageSelectionChanged: cubit.updatePageSelection,
      onPageToggled: cubit.togglePage,
      onPagesCounted: cubit.setPageCount,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onMerge: cubit.merge,
    );
  }

  final VoidCallback onAddFiles;
  final ValueChanged<int> onRemoveFile;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(int index, String value) onPageSelectionChanged;
  final void Function(int index, int page) onPageToggled;

  /// The screen opened a file for its previews and knows its page count.
  final void Function(String filePath, int pageCount) onPagesCounted;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onMerge;
}
