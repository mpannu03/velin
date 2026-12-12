import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('ImageToPdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = ImageToPdfState();

      final viewModel = ImageToPdfViewModel.fromState(state);

      expect(viewModel.inputs, state.inputs);
      expect(viewModel.viewMode, state.viewMode);
      expect(viewModel.pageSize, state.pageSize);
      expect(viewModel.orientation, state.orientation);
      expect(viewModel.fit, state.fit);
      expect(viewModel.outputFileName, state.outputFileName);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canConvert, state.canConvert);
    });

    test('equal states give equal view models', () {
      expect(
        ImageToPdfViewModel.fromState(const ImageToPdfState()),
        ImageToPdfViewModel.fromState(const ImageToPdfState()),
      );
    });
  });
}
