import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockAddWatermarkCubit extends MockCubit<AddWatermarkState>
    implements AddWatermarkCubit;

void main() {
  late MockAddWatermarkCubit cubit;
  late ToolTaskHandle task;
  late AddWatermarkActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockAddWatermarkCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickWatermarkImage()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.applyWatermark()).thenAnswer((_) async {});

    actions = AddWatermarkActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('AddWatermarkActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onPickWatermarkImage()
        ..onClearWatermarkImage()
        ..onTypeChanged(WatermarkType.values.last)
        ..onTextChanged('x')
        ..onFontNameChanged(null)
        ..onFontSizeChanged(0.5)
        ..onColorHexChanged('x')
        ..onOpacityChanged(0.5)
        ..onRotationChanged(0.5)
        ..onPositionChanged(WatermarkPosition.values.last)
        ..onXOffsetChanged(0.5)
        ..onYOffsetChanged(0.5)
        ..onImageWidthPercentChanged(0.5)
        ..onLayerChanged(WatermarkLayer.values.last)
        ..onScopeChanged(WatermarkPageScope.values.last)
        ..onSelectionChanged('x')
        ..onOutputFileNameChanged('x')
        ..onChooseOutputFolder()
        ..onApplyWatermark();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.pickWatermarkImage()).called(1);
      verify(() => cubit.clearWatermarkImage()).called(1);
      verify(() => cubit.changeType(WatermarkType.values.last)).called(1);
      verify(() => cubit.updateText('x')).called(1);
      verify(() => cubit.changeFontName(null)).called(1);
      verify(() => cubit.changeFontSize(0.5)).called(1);
      verify(() => cubit.changeColorHex('x')).called(1);
      verify(() => cubit.changeOpacity(0.5)).called(1);
      verify(() => cubit.changeRotation(0.5)).called(1);
      verify(() => cubit.changePosition(WatermarkPosition.values.last))
          .called(1);
      verify(() => cubit.changeXOffset(0.5)).called(1);
      verify(() => cubit.changeYOffset(0.5)).called(1);
      verify(() => cubit.changeImageWidthPercent(0.5)).called(1);
      verify(() => cubit.changeLayer(WatermarkLayer.values.last)).called(1);
      verify(() => cubit.changeScope(WatermarkPageScope.values.last)).called(1);
      verify(() => cubit.updateSelection('x')).called(1);
      verify(() => cubit.updateOutputFileName('x')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.applyWatermark()).called(1);
    });
  });
}
