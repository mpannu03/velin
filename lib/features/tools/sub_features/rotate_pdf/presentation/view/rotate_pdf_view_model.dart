import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Rotate PDF screen shows. Data only; its callbacks are in
/// `RotatePdfActions`.
class RotatePdfViewModel extends Equatable {
  const RotatePdfViewModel({
    required this.inputFilePath,
    required this.direction,
    required this.scope,
    required this.selection,
    required this.outputFileName,
    required this.outputDirectory,
    required this.isSubmitting,
    required this.canRotate,
  });

  factory RotatePdfViewModel.fromState(RotatePdfState state) {
    return RotatePdfViewModel(
      inputFilePath: state.inputFilePath,
      direction: state.direction,
      scope: state.scope,
      selection: state.selection,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      isSubmitting: state.isSubmitting,
      canRotate: state.canRotate,
    );
  }

  final String? inputFilePath;
  final RotatePdfDirection direction;
  final RotatePdfPageScope scope;
  final String selection;
  final String? outputFileName;
  final String? outputDirectory;
  final bool isSubmitting;
  final bool canRotate;

  @override
  List<Object?> get props => [
    inputFilePath,
    direction,
    scope,
    selection,
    outputFileName,
    outputDirectory,
    isSubmitting,
    canRotate,
  ];
}
