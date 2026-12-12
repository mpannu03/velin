import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/pdf_to_image.dart';

import '../../../../../../helpers/helpers.dart';

class MockPdfToImageCubit extends MockCubit<PdfToImageState>
    implements PdfToImageCubit;

void main() {
  late MockPdfToImageCubit cubit;

  setUp(() {
    cubit = MockPdfToImageCubit();
    when(() => cubit.task).thenReturn(ToolTaskHandle());

    getIt.registerFactory<PdfToImageCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  group('PdfToImagePage', () {
    testWidgets('renders the pdf to image view', (tester) async {
      when(() => cubit.state).thenReturn(const PdfToImageState());

      await pumpApp(tester, const PdfToImagePage());

      final view = tester.widget<PdfToImageView>(find.byType(PdfToImageView));
      expect(
        view.viewModel,
        PdfToImageViewModel.fromState(const PdfToImageState()),
      );
      expect(view.actions.task, same(cubit.task));
    });
  });
}
