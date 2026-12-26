import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockRotatePdfCubit extends MockCubit<RotatePdfState>
    implements RotatePdfCubit;

void main() {
  late MockRotatePdfCubit cubit;
  late ToolTaskHandle task;
  late RotatePdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockRotatePdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.rotate()).thenAnswer((_) async {});

    actions = RotatePdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('RotatePdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onDirectionChanged(RotatePdfDirection.values.last)
        ..onScopeChanged(RotatePdfPageScope.values.last)
        ..onSelectionChanged('x')
        ..onOutputFileNameChanged('x')
        ..onChooseOutputFolder()
        ..onRotate();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.changeDirection(RotatePdfDirection.values.last))
          .called(1);
      verify(() => cubit.changeScope(RotatePdfPageScope.values.last)).called(1);
      verify(() => cubit.updateSelection('x')).called(1);
      verify(() => cubit.updateOutputFileName('x')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.rotate()).called(1);
    });
  });
}
