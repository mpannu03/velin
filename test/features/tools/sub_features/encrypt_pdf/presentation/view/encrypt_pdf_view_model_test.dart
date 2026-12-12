import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('EncryptPdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = EncryptPdfState();

      final viewModel = EncryptPdfViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.inputFilePath);
      expect(viewModel.outputFileName, state.outputFileName);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.userPassword, state.userPassword);
      expect(viewModel.ownerPassword, state.ownerPassword);
      expect(viewModel.level, state.level);
      expect(viewModel.permissions, state.permissions);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canProtect, state.canProtect);
    });

    test('equal states give equal view models', () {
      expect(
        EncryptPdfViewModel.fromState(const EncryptPdfState()),
        EncryptPdfViewModel.fromState(const EncryptPdfState()),
      );
    });
  });
}
