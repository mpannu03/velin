import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/rotate_pdf.dart';

import '../../../../../../helpers/helpers.dart';

class MockRotatePdfCubit extends MockCubit<RotatePdfState>
    implements RotatePdfCubit;

void main() {
  late MockRotatePdfCubit cubit;

  setUp(() {
    cubit = MockRotatePdfCubit();
    when(() => cubit.task).thenReturn(ToolTaskHandle());

    getIt.registerFactory<RotatePdfCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  group('RotatePdfPage', () {
    testWidgets('renders the rotate pdf view', (tester) async {
      when(() => cubit.state).thenReturn(const RotatePdfState());

      await pumpApp(tester, const RotatePdfPage());

      final view = tester.widget<RotatePdfView>(find.byType(RotatePdfView));
      expect(
        view.viewModel,
        RotatePdfViewModel.fromState(const RotatePdfState()),
      );
      expect(view.actions.task, same(cubit.task));
    });
  });
}
