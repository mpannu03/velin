import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/merge_pdf.dart';

class MockMergePdfCubit extends MockCubit<MergePdfState>
    implements MergePdfCubit;

void main() {
  late MockMergePdfCubit cubit;
  late ToolTaskHandle task;
  late MergePdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockMergePdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFiles()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.merge()).thenAnswer((_) async {});

    actions = MergePdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('MergePdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onAddFiles()
        ..onRemoveFile(1)
        ..onReorder(0, 2)
        ..onPageSelectionChanged(1, '3-4')
        ..onPageToggled(1, 5)
        ..onPagesCounted('/a.pdf', 9)
        ..onOutputFileNameChanged('out.pdf')
        ..onChooseOutputFolder()
        ..onMerge();

      verify(() => cubit.pickFiles()).called(1);
      verify(() => cubit.removeFile(1)).called(1);
      verify(() => cubit.reorderFiles(0, 2)).called(1);
      verify(() => cubit.updatePageSelection(1, '3-4')).called(1);
      verify(() => cubit.togglePage(1, 5)).called(1);
      verify(() => cubit.setPageCount('/a.pdf', 9)).called(1);
      verify(() => cubit.updateOutputFileName('out.pdf')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.merge()).called(1);
    });
  });
}
