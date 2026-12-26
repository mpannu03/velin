import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/merge_pdf.dart';

import '../../../../../../helpers/helpers.dart';

class MockMergePdfCubit extends MockCubit<MergePdfState>
    implements MergePdfCubit;

void main() {
  late MockMergePdfCubit cubit;
  late ToolTaskHandle task;

  setUp(() {
    cubit = MockMergePdfCubit();
    task = ToolTaskHandle();
    when(() => cubit.task).thenReturn(task);

    getIt.registerFactory<MergePdfCubit>(() => cubit);
  });

  tearDown(() {
    task.dispose();
    return getIt.reset();
  });

  group('MergePdfPage', () {
    testWidgets('shows the view built from the state and the cubit', (
      tester,
    ) async {
      const state = MergePdfState(
        inputs: [MergePdfToolInput(filePath: '/a.pdf')],
      );
      when(() => cubit.state).thenReturn(state);

      await pumpApp(tester, const MergePdfPage());

      final view = tester.widget<MergePdfView>(find.byType(MergePdfView));
      expect(view.viewModel, MergePdfViewModel.fromState(state));
      expect(view.actions.task, same(task));
    });
  });
}
