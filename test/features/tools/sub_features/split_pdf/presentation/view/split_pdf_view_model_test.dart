import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('SplitPdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = SplitPdfState();

      final viewModel = SplitPdfViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.inputFilePath);
      expect(viewModel.mode, state.mode);
      expect(viewModel.selections, state.selections);
      expect(viewModel.pageCount, state.pageCount);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canSplit, state.canSplit);
    });

    test('equal states give equal view models', () {
      expect(
        SplitPdfViewModel.fromState(const SplitPdfState()),
        SplitPdfViewModel.fromState(const SplitPdfState()),
      );
    });
  });
}
