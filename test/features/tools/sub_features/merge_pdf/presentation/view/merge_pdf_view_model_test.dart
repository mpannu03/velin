import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/merge_pdf.dart';

void main() {
  group('MergePdfViewModel.fromState', () {
    test('copies what the screen shows from the state', () {
      const state = MergePdfState(
        inputs: [MergePdfToolInput(filePath: '/a.pdf', pageSelection: '1-2')],
        outputFileName: 'out.pdf',
        outputDirectory: '/docs',
      );

      expect(
        MergePdfViewModel.fromState(state),
        const MergePdfViewModel(
          inputs: [MergePdfToolInput(filePath: '/a.pdf', pageSelection: '1-2')],
          outputFileName: 'out.pdf',
          outputDirectory: '/docs',
          hasInputFiles: true,
          canMerge: true,
        ),
      );
    });

    test('cannot merge while submitting or without input files', () {
      final submitting = MergePdfViewModel.fromState(
        const MergePdfState(
          inputs: [MergePdfToolInput(filePath: '/a.pdf')],
          outputDirectory: '/docs',
          isSubmitting: true,
        ),
      );
      final empty = MergePdfViewModel.fromState(const MergePdfState());

      expect(submitting.isSubmitting, isTrue);
      expect(submitting.canMerge, isFalse);
      expect(empty.hasInputFiles, isFalse);
      expect(empty.canMerge, isFalse);
    });

    test('equal states give equal view models', () {
      expect(
        MergePdfViewModel.fromState(const MergePdfState()),
        MergePdfViewModel.fromState(const MergePdfState()),
      );
    });
  });
}
