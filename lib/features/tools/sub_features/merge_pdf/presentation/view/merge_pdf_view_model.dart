import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/presentation/bloc/bloc.dart';

/// What the Merge PDF screen shows. Data only; its callbacks are in
/// `MergePdfActions`.
class MergePdfViewModel extends Equatable {
  const MergePdfViewModel({
    this.inputs = const [],
    this.outputFileName = '',
    this.outputDirectory,
    this.isSubmitting = false,
    this.hasInputFiles = false,
    this.canMerge = false,
  });

  factory MergePdfViewModel.fromState(MergePdfState state) {
    return MergePdfViewModel(
      inputs: state.inputs,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      isSubmitting: state.isSubmitting,
      hasInputFiles: state.hasInputFiles,
      canMerge: state.canMerge,
    );
  }

  final List<MergePdfToolInput> inputs;
  final String outputFileName;
  final String? outputDirectory;
  final bool isSubmitting;
  final bool hasInputFiles;
  final bool canMerge;

  @override
  List<Object?> get props => [
    inputs,
    outputFileName,
    outputDirectory,
    isSubmitting,
    hasInputFiles,
    canMerge,
  ];
}
