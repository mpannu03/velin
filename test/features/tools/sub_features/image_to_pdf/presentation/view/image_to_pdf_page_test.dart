import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/image_to_pdf.dart';

import '../../../../../../helpers/helpers.dart';

class MockImageToPdfCubit extends MockCubit<ImageToPdfState>
    implements ImageToPdfCubit;

void main() {
  late MockImageToPdfCubit cubit;

  setUp(() {
    cubit = MockImageToPdfCubit();
    when(() => cubit.task).thenReturn(ToolTaskHandle());

    getIt.registerFactory<ImageToPdfCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  group('ImageToPdfPage', () {
    testWidgets('renders the image to PDF view', (tester) async {
      when(() => cubit.state).thenReturn(const ImageToPdfState());

      await pumpApp(tester, const ImageToPdfPage());

      final view = tester.widget<ImageToPdfView>(find.byType(ImageToPdfView));
      expect(
        view.viewModel,
        ImageToPdfViewModel.fromState(const ImageToPdfState()),
      );
      expect(view.actions.task, same(cubit.task));
    });
  });
}
