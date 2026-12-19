import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockDecryptPdfCubit extends MockCubit<DecryptPdfState>
    implements DecryptPdfCubit;

void main() {
  late MockDecryptPdfCubit cubit;
  late ToolTaskHandle task;
  late DecryptPdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockDecryptPdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.unlock()).thenAnswer((_) async {});

    actions = DecryptPdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('DecryptPdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onPasswordChanged('x')
        ..onOutputFileNameChanged('x')
        ..onChooseOutputFolder()
        ..onUnlock();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.updatePassword('x')).called(1);
      verify(() => cubit.updateOutputFileName('x')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.unlock()).called(1);
    });
  });
}
