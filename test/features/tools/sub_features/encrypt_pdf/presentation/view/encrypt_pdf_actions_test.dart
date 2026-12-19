import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockEncryptPdfCubit extends MockCubit<EncryptPdfState>
    implements EncryptPdfCubit;

void main() {
  late MockEncryptPdfCubit cubit;
  late ToolTaskHandle task;
  late EncryptPdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockEncryptPdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.protect()).thenAnswer((_) async {});

    actions = EncryptPdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('EncryptPdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onUserPasswordChanged('x')
        ..onOwnerPasswordChanged('x')
        ..onLevelChanged(EncryptPdfEncryptionLevel.values.last)
        ..onPermissionsChanged(EncryptPdfPermissionPreset.values.last)
        ..onOutputFileNameChanged('x')
        ..onChooseOutputFolder()
        ..onProtect();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.updateUserPassword('x')).called(1);
      verify(() => cubit.updateOwnerPassword('x')).called(1);
      verify(() => cubit.changeLevel(EncryptPdfEncryptionLevel.values.last))
          .called(1);
      verify(
        () => cubit.changePermissions(EncryptPdfPermissionPreset.values.last),
      ).called(1);
      verify(() => cubit.updateOutputFileName('x')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.protect()).called(1);
    });
  });
}
