import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/models/models.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/presentation/view/merge_pdf_actions.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/presentation/widgets/merge_file_card.dart';
import 'package:velin/shared/theme/theme.dart';

/// The files to merge, top to bottom in the order they are joined. A file
/// moves by dragging its handle or with its arrows.
class MergeFileList extends StatelessWidget {
  const MergeFileList({required this.inputs, required this.actions, super.key});

  final List<MergePdfToolInput> inputs;
  final MergePdfActions actions;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: inputs.length,
      onReorderItem: actions.onReorder,
      itemBuilder: (context, index) {
        final input = inputs[index];

        return Padding(
          key: _keyOf(index),
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: MergeFileCard(
            input: input,
            index: index,
            onSelectionChanged: (value) =>
                actions.onPageSelectionChanged(index, value),
            onPageToggled: (page) => actions.onPageToggled(index, page),
            onPagesCounted: (count) =>
                actions.onPagesCounted(input.filePath, count),
            onMoveUp: index == 0
                ? null
                : () => actions.onReorder(index, index - 1),
            onMoveDown: index == inputs.length - 1
                ? null
                : () => actions.onReorder(index, index + 1),
            onRemove: () => actions.onRemoveFile(index),
          ),
        );
      },
    );
  }

  /// Follows a file when it moves; the same file added twice is told apart
  /// by which of the two it is.
  Key _keyOf(int index) {
    final path = inputs[index].filePath;
    final earlier = inputs.take(index).where((i) => i.filePath == path).length;
    return ValueKey((path, earlier));
  }
}
