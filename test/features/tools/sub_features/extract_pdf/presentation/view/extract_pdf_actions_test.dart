import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockExtractPdfCubit extends MockCubit<ExtractPdfState>
    implements ExtractPdfCubit;

void main() {
  late MockExtractPdfCubit cubit;
  late ToolTaskHandle task;
  late ExtractPdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockExtractPdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.extract()).thenAnswer((_) async {});

    actions = ExtractPdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('ExtractPdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onSelectionChanged('x')
        ..onOutputFileNameChanged('x')
        ..onChooseOutputFolder()
        ..onExtract();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.updateSelection('x')).called(1);
      verify(() => cubit.updateOutputFileName('x')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.extract()).called(1);
    });
  });
}
