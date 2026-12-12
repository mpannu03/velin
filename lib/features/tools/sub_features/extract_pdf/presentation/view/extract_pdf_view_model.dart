import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Extract PDF screen shows. Data only; its callbacks are in
/// `ExtractPdfActions`.
class ExtractPdfViewModel extends Equatable {
  const ExtractPdfViewModel({
    required this.inputFilePath,
    required this.pageSelection,
    required this.outputFileName,
    required this.outputDirectory,
    required this.isSubmitting,
    required this.canExtract,
  });

  factory ExtractPdfViewModel.fromState(ExtractPdfState state) {
    return ExtractPdfViewModel(
      inputFilePath: state.filePath,
      pageSelection: state.pageSelection,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      isSubmitting: state.isSubmitting,
      canExtract: state.canExtract,
    );
  }

  final String? inputFilePath;
  final String? pageSelection;
  final String? outputFileName;
  final String? outputDirectory;
  final bool isSubmitting;
  final bool canExtract;

  @override
  List<Object?> get props => [
    inputFilePath,
    pageSelection,
    outputFileName,
    outputDirectory,
    isSubmitting,
    canExtract,
  ];
}
