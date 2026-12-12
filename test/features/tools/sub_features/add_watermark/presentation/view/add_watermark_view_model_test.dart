import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

void main() {
  group('AddWatermarkViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = AddWatermarkState();

      final viewModel = AddWatermarkViewModel.fromState(state);

      expect(viewModel.inputFilePath, state.inputFilePath);
      expect(viewModel.outputFileName, state.outputFileName);
      expect(viewModel.outputDirectory, state.outputDirectory);
      expect(viewModel.type, state.type);
      expect(viewModel.text, state.text);
      expect(viewModel.imageFilePath, state.imageFilePath);
      expect(viewModel.fontName, state.fontName);
      expect(viewModel.fontSize, state.fontSize);
      expect(viewModel.colorHex, state.colorHex);
      expect(viewModel.opacity, state.opacity);
      expect(viewModel.rotation, state.rotation);
      expect(viewModel.position, state.position);
      expect(viewModel.xOffset, state.xOffset);
      expect(viewModel.yOffset, state.yOffset);
      expect(viewModel.imageWidthPercent, state.imageWidthPercent);
      expect(viewModel.layer, state.layer);
      expect(viewModel.scope, state.scope);
      expect(viewModel.selection, state.selection);
      expect(viewModel.isSubmitting, state.isSubmitting);
      expect(viewModel.canApplyWatermark, state.canApplyWatermark);
    });

    test('equal states give equal view models', () {
      expect(
        AddWatermarkViewModel.fromState(const AddWatermarkState()),
        AddWatermarkViewModel.fromState(const AddWatermarkState()),
      );
    });
  });
}
