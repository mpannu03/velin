import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../../../../helpers/helpers.dart';

void main() {
  MergePdfActions createActions({
    ToolTaskHandle? task,
    VoidCallback? onBack,
    VoidCallback? onAddFiles,
    ValueChanged<String>? onOutputFileNameChanged,
    VoidCallback? onChooseOutputFolder,
    VoidCallback? onMerge,
  }) {
    return MergePdfActions(
      task: task ?? ToolTaskHandle(),
      onBack: onBack ?? () {},
      onAddFiles: onAddFiles ?? () {},
      onRemoveFile: (_) {},
      onReorder: (_, _) {},
      onPageSelectionChanged: (_, _) {},
      onPageToggled: (_, _) {},
      onPagesCounted: (_, _) {},
      onOutputFileNameChanged: onOutputFileNameChanged ?? (_) {},
      onChooseOutputFolder: onChooseOutputFolder ?? () {},
      onMerge: onMerge ?? () {},
    );
  }

  Future<void> pumpLayout(
    WidgetTester tester,
    MergePdfViewModel viewModel, {
    MergePdfActions? actions,
  }) {
    return pumpApp(
      tester,
      MergePdfDesktopLayout(
        viewModel: viewModel,
        actions: actions ?? createActions(),
      ),
    );
  }

  MergePdfToolInput input(String filePath, {String? pageSelection}) {
    return MergePdfToolInput(filePath: filePath, pageSelection: pageSelection);
  }

  final withOneFile = MergePdfViewModel(
    inputs: [input('/documents/source.pdf')],
    hasInputFiles: true,
  );

  group('MergePdfDesktopLayout', () {
    testWidgets('asks for files when there are none', (tester) async {
      var addFilesCalled = false;
      await pumpLayout(
        tester,
        const MergePdfViewModel(),
        actions: createActions(onAddFiles: () => addFilesCalled = true),
      );

      expect(find.byType(MergeFileList), findsNothing);
      await tester.tap(find.text(testL10n.toolsAddFiles));
      expect(addFilesCalled, isTrue);
    });

    testWidgets('names the number of pages on the button once known', (
      tester,
    ) async {
      String label() =>
          tester.widget<ToolActionBar>(find.byType(ToolActionBar)).label;

      await pumpLayout(tester, withOneFile);
      expect(label(), 'Merge');

      await pumpLayout(
        tester,
        MergePdfViewModel(
          inputs: [input('/documents/source.pdf')],
          hasInputFiles: true,
          totalPages: 47,
        ),
      );
      expect(label(), 'Merge 47 pages');
    });

    testWidgets('hides output controls when there are no input files', (
      tester,
    ) async {
      await pumpLayout(tester, const MergePdfViewModel());

      expect(find.byType(OutputFilePicker), findsNothing);
      expect(find.byType(ToolActionBar), findsNothing);
    });

    testWidgets('renders output controls when input files exist', (
      tester,
    ) async {
      await pumpLayout(
        tester,
        MergePdfViewModel(
          inputs: [
            input('/documents/first.pdf'),
            input('/documents/second.pdf'),
          ],
          hasInputFiles: true,
        ),
      );

      expect(find.byType(OutputFilePicker), findsOneWidget);
      expect(find.byType(ToolActionBar), findsOneWidget);
    });

    testWidgets('passes output values to the output picker', (tester) async {
      await pumpLayout(
        tester,
        MergePdfViewModel(
          inputs: [input('/documents/source.pdf')],
          hasInputFiles: true,
          outputFileName: 'combined.pdf',
          outputDirectory: '/documents/output',
        ),
      );

      final picker = tester.widget<OutputFilePicker>(
        find.byType(OutputFilePicker),
      );

      expect(picker.fileName, 'combined.pdf');
      expect(picker.directoryPath, '/documents/output');
    });

    testWidgets('passes submitting and action state to ToolActionBar', (
      tester,
    ) async {
      await pumpLayout(
        tester,
        MergePdfViewModel(
          inputs: [input('/documents/source.pdf')],
          hasInputFiles: true,
          isSubmitting: true,
        ),
      );

      final actionBar = tester.widget<ToolActionBar>(
        find.byType(ToolActionBar),
      );

      expect(actionBar.isSubmitting, isTrue);
      expect(actionBar.canAction, isFalse);
    });

    testWidgets('gives the action bar the task and the scaffold onBack', (
      tester,
    ) async {
      final task = ToolTaskHandle();
      addTearDown(task.dispose);
      var backCalled = false;

      await pumpLayout(
        tester,
        withOneFile,
        actions: createActions(task: task, onBack: () => backCalled = true),
      );

      expect(
        tester.widget<ToolActionBar>(find.byType(ToolActionBar)).task,
        same(task),
      );

      tester.widget<ToolScaffold>(find.byType(ToolScaffold)).onBack?.call();

      expect(backCalled, isTrue);
    });

    testWidgets('a file can be added next to the title', (tester) async {
      var addFilesCalled = false;
      await pumpLayout(
        tester,
        withOneFile,
        actions: createActions(onAddFiles: () => addFilesCalled = true),
      );

      await tester.tap(find.text(testL10n.toolsAddFiles));

      expect(addFilesCalled, isTrue);
    });

    testWidgets('forwards output picker callbacks', (tester) async {
      var fileName = '';
      var chooseFolderCalled = false;

      await pumpLayout(
        tester,
        withOneFile,
        actions: createActions(
          onOutputFileNameChanged: (value) => fileName = value,
          onChooseOutputFolder: () => chooseFolderCalled = true,
        ),
      );

      final picker = tester.widget<OutputFilePicker>(
        find.byType(OutputFilePicker),
      );

      picker.onFileNameChanged?.call('combined.pdf');
      picker.onChooseFolder();

      expect(fileName, 'combined.pdf');
      expect(chooseFolderCalled, isTrue);
    });

    testWidgets('forwards merge action callback', (tester) async {
      var mergeCalled = false;

      await pumpLayout(
        tester,
        MergePdfViewModel(
          inputs: [input('/documents/source.pdf')],
          hasInputFiles: true,
          canMerge: true,
        ),
        actions: createActions(onMerge: () => mergeCalled = true),
      );

      tester.widget<ToolActionBar>(find.byType(ToolActionBar)).onAction();

      expect(mergeCalled, isTrue);
    });
  });
}
