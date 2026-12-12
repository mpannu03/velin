import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('RotatePdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = RotatePdfState();

      final viewModel = RotatePdfViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.inputFilePath);
      expect(viewModel.direction, state.direction);
      expect(viewModel.scope, state.scope);
      expect(viewModel.selection, state.selection);
      expect(viewModel.outputFileName, state.outputFileName);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canRotate, state.canRotate);
    });

    test('equal states give equal view models', () {
      expect(
        RotatePdfViewModel.fromState(const RotatePdfState()),
        RotatePdfViewModel.fromState(const RotatePdfState()),
      );
    });
  });
}
