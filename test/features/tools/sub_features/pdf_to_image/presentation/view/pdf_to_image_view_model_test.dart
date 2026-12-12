import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('PdfToImageViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = PdfToImageState();

      final viewModel = PdfToImageViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.inputFilePath);
      expect(viewModel.scope, state.scope);
      expect(viewModel.selection, state.selection);
      expect(viewModel.format, state.format);
      expect(viewModel.colorMode, state.colorMode);
      expect(viewModel.dpi, state.dpi);
      expect(viewModel.quality, state.quality);
      expect(viewModel.supportsQuality, state.supportsQuality);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canConvert, state.canConvert);
    });

    test('equal states give equal view models', () {
      expect(
        PdfToImageViewModel.fromState(const PdfToImageState()),
        PdfToImageViewModel.fromState(const PdfToImageState()),
      );
    });
  });
}
