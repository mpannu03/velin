import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../../../../helpers/golden.dart';

const _inputs = [
  MergePdfToolInput(filePath: '/home/ada/Documents/Quarterly report.pdf'),
  MergePdfToolInput(
    filePath: '/home/ada/Documents/Appendix.pdf',
    pageSelection: '1-3, 7',
  ),
];

MergePdfActions _actions({ToolTaskHandle? task}) => MergePdfActions(
  task: task ?? ToolTaskHandle(),
  onBack: () {},
  onAddFiles: () {},
  onRemoveFile: (_) {},
  onReorder: (_, _) {},
  onPageSelectionChanged: (_, _) {},
  onOutputFileNameChanged: (_) {},
  onChooseOutputFolder: () {},
  onMerge: () {},
);

void main() {
  viewGoldenTest(
    'merge pdf without files',
    fileName: 'merge_pdf_empty',
    builder: () =>
        MergePdfView(viewModel: const MergePdfViewModel(), actions: _actions()),
  );

  viewGoldenTest(
    'merge pdf with files picked',
    fileName: 'merge_pdf_files',
    builder: () => MergePdfView(
      viewModel: const MergePdfViewModel(
        inputs: _inputs,
        outputFileName: 'Merged',
        outputDirectory: '/home/ada/Documents',
        hasInputFiles: true,
        canMerge: true,
      ),
      actions: _actions(),
    ),
  );

  viewGoldenTest(
    'merge pdf while merging',
    fileName: 'merge_pdf_merging',
    builder: () => MergePdfView(
      viewModel: const MergePdfViewModel(
        inputs: _inputs,
        outputFileName: 'Merged',
        outputDirectory: '/home/ada/Documents',
        isSubmitting: true,
        hasInputFiles: true,
      ),
      // A fixed progress: an indeterminate indicator never settles.
      actions: _actions(task: ToolTaskHandle()..running(0.4)),
    ),
  );
}
