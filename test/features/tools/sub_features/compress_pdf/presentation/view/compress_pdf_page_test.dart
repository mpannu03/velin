import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/compress_pdf/compress_pdf.dart';

import '../../../../../../helpers/helpers.dart';

class MockCompressPdfCubit extends MockCubit<CompressPdfState>
    implements CompressPdfCubit;

void main() {
  late MockCompressPdfCubit cubit;

  setUp(() {
    cubit = MockCompressPdfCubit();
    when(() => cubit.task).thenReturn(ToolTaskHandle());

    getIt.registerFactory<CompressPdfCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  group('CompressPdfPage', () {
    testWidgets('renders the compress PDF view', (tester) async {
      when(() => cubit.state).thenReturn(const CompressPdfState());

      await pumpApp(tester, const CompressPdfPage());

      final view = tester.widget<CompressPdfView>(find.byType(CompressPdfView));
      expect(
        view.viewModel,
        CompressPdfViewModel.fromState(const CompressPdfState()),
      );
      expect(view.actions.task, same(cubit.task));
    });
  });
}
