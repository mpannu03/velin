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
    ValueChanged<int>? onRemoveFile,
    void Function(int oldIndex, int newIndex)? onReorder,
    void Function(int index, String value)? onPageSelectionChanged,
    ValueChanged<String>? onOutputFileNameChanged,
    VoidCallback? onChooseOutputFolder,
    VoidCallback? onMerge,
  }) {
    return MergePdfActions(
      task: task ?? ToolTaskHandle(),
      onBack: onBack ?? () {},
      onAddFiles: onAddFiles ?? () {},
      onRemoveFile: onRemoveFile ?? (_) {},
      onReorder: onReorder ?? (_, _) {},
      onPageSelectionChanged: onPageSelectionChanged ?? (_, _) {},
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
    testWidgets('renders the multi-file picker', (tester) async {
      await pumpLayout(tester, const MergePdfViewModel());

      expect(find.byType(MultiFilePicker), findsOneWidget);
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

    testWidgets('passes file paths and page selections to the picker', (
      tester,
    ) async {
      await pumpLayout(
        tester,
        MergePdfViewModel(
          inputs: [
            input('/documents/first.pdf', pageSelection: '1-5'),
            input('/documents/second.pdf', pageSelection: 'odd'),
          ],
          hasInputFiles: true,
        ),
      );

      final picker = tester.widget<MultiFilePicker>(
        find.byType(MultiFilePicker),
      );

      expect(picker.filePaths, [
        '/documents/first.pdf',
        '/documents/second.pdf',
      ]);
      expect(picker.pageSelections, ['1-5', 'odd']);
      expect(picker.showPageSelection, isTrue);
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

    testWidgets('forwards file picker callbacks', (tester) async {
      var addFilesCalled = false;
      var removedIndex = -1;
      var reorderedOldIndex = -1;
      var reorderedNewIndex = -1;
      var selectionIndex = -1;
      var selectionValue = '';

      await pumpLayout(
        tester,
        MergePdfViewModel(
          inputs: [
            input('/documents/first.pdf'),
            input('/documents/second.pdf'),
          ],
          hasInputFiles: true,
        ),
        actions: createActions(
          onAddFiles: () => addFilesCalled = true,
          onRemoveFile: (index) => removedIndex = index,
          onReorder: (oldIndex, newIndex) {
            reorderedOldIndex = oldIndex;
            reorderedNewIndex = newIndex;
          },
          onPageSelectionChanged: (index, value) {
            selectionIndex = index;
            selectionValue = value;
          },
        ),
      );

      final picker = tester.widget<MultiFilePicker>(
        find.byType(MultiFilePicker),
      );

      picker.onAddFiles();
      picker.onRemoveFile(1);
      picker.onReorderItem(0, 1);
      picker.onPageSelectionChanged?.call(1, '2-4');

      expect(addFilesCalled, isTrue);
      expect(removedIndex, 1);
      expect(reorderedOldIndex, 0);
      expect(reorderedNewIndex, 1);
      expect(selectionIndex, 1);
      expect(selectionValue, '2-4');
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
