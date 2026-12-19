import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockImageToPdfCubit extends MockCubit<ImageToPdfState>
    implements ImageToPdfCubit;

void main() {
  late MockImageToPdfCubit cubit;
  late ToolTaskHandle task;
  late ImageToPdfActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockImageToPdfCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickImages()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.convert()).thenAnswer((_) async {});

    actions = ImageToPdfActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('ImageToPdfActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onAddImages()
        ..onRemoveImage(1)
        ..onReorder(1, 1)
        ..onViewModeChanged(ImagePickerViewMode.values.last)
        ..onPageSizeChanged(ImageToPdfPageSize.values.last)
        ..onOrientationChanged(ImageToPdfOrientation.values.last)
        ..onFitChanged(ImageToPdfFit.values.last)
        ..onOutputFileNameChanged('x')
        ..onChooseOutputFolder()
        ..onConvert();

      verify(() => cubit.pickImages()).called(1);
      verify(() => cubit.removeImage(1)).called(1);
      verify(() => cubit.reorderImages(1, 1)).called(1);
      verify(() => cubit.changeViewMode(ImagePickerViewMode.values.last))
          .called(1);
      verify(() => cubit.changePageSize(ImageToPdfPageSize.values.last))
          .called(1);
      verify(() => cubit.changeOrientation(ImageToPdfOrientation.values.last))
          .called(1);
      verify(() => cubit.changeFit(ImageToPdfFit.values.last)).called(1);
      verify(() => cubit.updateOutputFileName('x')).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.convert()).called(1);
    });
  });
}
