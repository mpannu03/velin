import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/extract_pdf/extract_pdf.dart';

import '../../../../../../helpers/helpers.dart';

class MockExtractPdfCubit extends MockCubit<ExtractPdfState>
    implements ExtractPdfCubit;

void main() {
  late MockExtractPdfCubit cubit;

  setUp(() {
    cubit = MockExtractPdfCubit();
    when(() => cubit.task).thenReturn(ToolTaskHandle());

    getIt.registerFactory<ExtractPdfCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  group('ExtractPdfPage', () {
    testWidgets('renders the extract PDF view', (tester) async {
      when(() => cubit.state).thenReturn(const ExtractPdfState());

      await pumpApp(tester, const ExtractPdfPage());

      final view = tester.widget<ExtractPdfView>(find.byType(ExtractPdfView));
      expect(
        view.viewModel,
        ExtractPdfViewModel.fromState(const ExtractPdfState()),
      );
      expect(view.actions.task, same(cubit.task));
    });
  });
}
