import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../../../../helpers/fake_page_previews.dart';
import '../../../../../../helpers/golden.dart';

const _file = '/home/ada/Documents/Quarterly report.pdf';

void main() {
  // Stands for the tools that work on one file: they share this frame.
  viewGoldenTest(
    'split pdf with a file picked',
    fileName: 'split_pdf_file',
    builder: () => PagePreviewScope(
      renderer: FakePagePreviews(const {_file: 14}),
      child: SplitPdfView(
        viewModel: const SplitPdfViewModel(
          inputFilePath: _file,
          mode: SplitPdfMode.bySelection,
          selections: ['1-5', '6-14'],
          pageCount: '',
          outputDirectory: '/home/ada/Documents',
          isSubmitting: false,
          canSplit: true,
        ),
        actions: SplitPdfActions(
          task: ToolTaskHandle(),
          onBack: () {},
          onPickFile: () {},
          onModeChanged: (_) {},
          onPageCountChanged: (_) {},
          onAddSelection: () {},
          onSelectionChanged: (_, _) {},
          onRemoveSelection: (_) {},
          onChooseOutputFolder: () {},
          onSplit: () {},
        ),
      ),
    ),
  );
}
