import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Compress PDF screen shows. Data only; its callbacks are in
/// `CompressPdfActions`.
class CompressPdfViewModel extends Equatable {
  const CompressPdfViewModel({
    required this.inputFilePath,
    required this.outputFileName,
    required this.outputDirectory,
    required this.quality,
    required this.isSubmitting,
    required this.canCompress,
  });

  factory CompressPdfViewModel.fromState(CompressPdfState state) {
    return CompressPdfViewModel(
      inputFilePath: state.inputFilePath,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      quality: state.quality,
      isSubmitting: state.isSubmitting,
      canCompress: state.canCompress,
    );
  }

  final String? inputFilePath;
  final String? outputFileName;
  final String? outputDirectory;
  final int quality;
  final bool isSubmitting;
  final bool canCompress;

  @override
  List<Object?> get props => [
    inputFilePath,
    outputFileName,
    outputDirectory,
    quality,
    isSubmitting,
    canCompress,
  ];
}
