import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../../../../helpers/fake_page_previews.dart';
import '../../../../../../helpers/golden.dart';

/// Every page number under a preview is centred text with a fractional width:
/// Linux rounds its edge 1px differently from Windows, one sliver per number,
/// and so does the label of each pages field (393 pixels, 0.038%, measured on
/// CI). 0.05% absorbs those slivers; anything larger still fails.
const _ciDiffThreshold = 0.0005;

const _inputs = [
  MergePdfToolInput(
    filePath: '/home/ada/Documents/Cover letter.pdf',
    pageCount: 2,
  ),
  MergePdfToolInput(
    filePath: '/home/ada/Documents/Quarterly report.pdf',
    pageSelection: '1-2, 4-5, 7-42',
    pageCount: 42,
  ),
  MergePdfToolInput(
    filePath: '/home/ada/Documents/Appendix.pdf',
    pageSelection: '1-3, 7',
    pageCount: 7,
  ),
];

/// The view with pictures of its files' pages.
Widget _withPreviews(Widget view) => PagePreviewScope(
  renderer: FakePagePreviews({
    for (final input in _inputs) input.filePath: input.pageCount!,
  }),
  child: view,
);

MergePdfActions _actions({ToolTaskHandle? task}) => MergePdfActions(
  task: task ?? ToolTaskHandle(),
  onBack: () {},
  onAddFiles: () {},
  onRemoveFile: (_) {},
  onReorder: (_, _) {},
  onPageSelectionChanged: (_, _) {},
  onPageToggled: (_, _) {},
  onPagesCounted: (_, _) {},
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
    ciDiffThreshold: _ciDiffThreshold,
    builder: () => _withPreviews(
      MergePdfView(
        viewModel: const MergePdfViewModel(
          inputs: _inputs,
          outputFileName: 'Merged',
          outputDirectory: '/home/ada/Documents',
          hasInputFiles: true,
          canMerge: true,
          totalPages: 46,
        ),
        actions: _actions(),
      ),
    ),
  );

  viewGoldenTest(
    'merge pdf with files in a small window',
    fileName: 'merge_pdf_small_window',
    ciDiffThreshold: _ciDiffThreshold,
    size: const Size(736, 560),
    builder: () => _withPreviews(
      MergePdfView(
        viewModel: const MergePdfViewModel(
          inputs: _inputs,
          outputFileName: 'Merged',
          outputDirectory: '/home/ada/Documents',
          hasInputFiles: true,
          canMerge: true,
          totalPages: 46,
        ),
        actions: _actions(),
      ),
    ),
  );

  viewGoldenTest(
    'merge pdf while merging',
    fileName: 'merge_pdf_merging',
    ciDiffThreshold: _ciDiffThreshold,
    builder: () => _withPreviews(
      MergePdfView(
        viewModel: const MergePdfViewModel(
          inputs: _inputs,
          outputFileName: 'Merged',
          outputDirectory: '/home/ada/Documents',
          isSubmitting: true,
          hasInputFiles: true,
          totalPages: 46,
        ),
        // A fixed progress: an indeterminate indicator never settles.
        actions: _actions(task: ToolTaskHandle()..running(0.4)),
      ),
    ),
  );
}
