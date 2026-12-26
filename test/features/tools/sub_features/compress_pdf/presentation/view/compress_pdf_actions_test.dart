import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockCompressPdfCubit extends MockCubit<CompressPdfState>
    implements CompressPdfCubit;

void main() {
  late MockCompressPdfCubit cubit;
  late ToolTaskHandle task;
  late CompressPdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockCompressPdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.compress()).thenAnswer((_) async {});

    actions = CompressPdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('CompressPdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onQualityChanged(1)
        ..onOutputFileNameChanged('x')
        ..onChooseOutputFolder()
        ..onCompress();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.changeQuality(1)).called(1);
      verify(() => cubit.updateOutputFileName('x')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.compress()).called(1);
    });
  });
}
