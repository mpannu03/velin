import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockSplitPdfCubit extends MockCubit<SplitPdfState>
    implements SplitPdfCubit;

void main() {
  late MockSplitPdfCubit cubit;
  late ToolTaskHandle task;
  late SplitPdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockSplitPdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.split()).thenAnswer((_) async {});

    actions = SplitPdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('SplitPdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onModeChanged(SplitPdfMode.values.last)
        ..onPageCountChanged('x')
        ..onAddSelection()
        ..onSelectionChanged(1, 'x')
        ..onRemoveSelection(1)
        ..onChooseOutputFolder()
        ..onSplit();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.changeMode(SplitPdfMode.values.last)).called(1);
      verify(() => cubit.updatePageCount('x')).called(1);
      verify(() => cubit.addSelection()).called(1);
      verify(() => cubit.updateSelection(1, 'x')).called(1);
      verify(() => cubit.removeSelection(1)).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.split()).called(1);
    });
  });
}
