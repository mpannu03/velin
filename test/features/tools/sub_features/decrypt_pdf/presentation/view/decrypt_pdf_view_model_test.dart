import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('DecryptPdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = DecryptPdfState();

      final viewModel = DecryptPdfViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.inputFilePath);
      expect(viewModel.outputFileName, state.outputFileName);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.password, state.password);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canDecrypt, state.canDecrypt);
    });

    test('equal states give equal view models', () {
      expect(
        DecryptPdfViewModel.fromState(const DecryptPdfState()),
        DecryptPdfViewModel.fromState(const DecryptPdfState()),
      );
    });
  });
}
