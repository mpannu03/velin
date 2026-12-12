import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('ExtractPdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = ExtractPdfState();

      final viewModel = ExtractPdfViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.filePath);
      expect(viewModel.pageSelection, state.pageSelection);
      expect(viewModel.outputFileName, state.outputFileName);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canExtract, state.canExtract);
    });

    test('equal states give equal view models', () {
      expect(
        ExtractPdfViewModel.fromState(const ExtractPdfState()),
        ExtractPdfViewModel.fromState(const ExtractPdfState()),
      );
    });
  });
}
