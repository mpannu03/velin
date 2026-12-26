import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

class MockPdfToImageCubit extends MockCubit<PdfToImageState>
    implements PdfToImageCubit;

void main() {
  late MockPdfToImageCubit cubit;
  late ToolTaskHandle task;
  late PdfToImageActions actions;
  var backCalls = 0;

  setUp(() {
    cubit = MockPdfToImageCubit();
    task = ToolTaskHandle();
    backCalls = 0;
    when(() => cubit.task).thenReturn(task);
    when(() => cubit.pickFile()).thenAnswer((_) async {});
    when(() => cubit.pickOutputDirectory()).thenAnswer((_) async {});
    when(() => cubit.convert()).thenAnswer((_) async {});

    actions = PdfToImageActions.of(cubit, onBack: () => backCalls++);
  });

  tearDown(() => task.dispose());

  group('PdfToImageActions.of', () {
    test("uses the cubit's task and the given onBack", () {
      actions.onBack();

      expect(actions.task, same(task));
      expect(backCalls, 1);
    });

    test('forwards every action to the cubit', () {
      actions
        ..onPickFile()
        ..onScopeChanged(PdfToImagePageScope.values.last)
        ..onSelectionChanged('x')
        ..onFormatChanged(PdfImageFormat.values.last)
        ..onColorModeChanged(PdfImageColorMode.values.last)
        ..onDpiChanged(1)
        ..onQualityChanged(1)
        ..onChooseOutputFolder()
        ..onConvert();

      verify(() => cubit.pickFile()).called(1);
      verify(() => cubit.changeScope(PdfToImagePageScope.values.last))
          .called(1);
      verify(() => cubit.updateSelection('x')).called(1);
      verify(() => cubit.changeFormat(PdfImageFormat.values.last)).called(1);
      verify(() => cubit.changeColorMode(PdfImageColorMode.values.last))
          .called(1);
      verify(() => cubit.changeDpi(1)).called(1);
      verify(() => cubit.changeQuality(1)).called(1);
      verify(() => cubit.pickOutputDirectory()).called(1);
      verify(() => cubit.convert()).called(1);
    });
  });
}
