import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('CompressPdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = CompressPdfState();

      final viewModel = CompressPdfViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.inputFilePath);
      expect(viewModel.outputFileName, state.outputFileName);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.quality, state.quality);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canCompress, state.canCompress);
    });

    test('equal states give equal view models', () {
      expect(
        CompressPdfViewModel.fromState(const CompressPdfState()),
        CompressPdfViewModel.fromState(const CompressPdfState()),
      );
    });
  });
}
