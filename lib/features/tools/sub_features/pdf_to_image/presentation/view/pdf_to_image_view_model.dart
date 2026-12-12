import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the PDF to Image screen shows. Data only; its callbacks are in
/// `PdfToImageActions`.
class PdfToImageViewModel extends Equatable {
  const PdfToImageViewModel({
    required this.inputFilePath,
    required this.scope,
    required this.selection,
    required this.format,
    required this.colorMode,
    required this.dpi,
    required this.quality,
    required this.supportsQuality,
    required this.outputDirectory,
    required this.isSubmitting,
    required this.canConvert,
  });

  factory PdfToImageViewModel.fromState(PdfToImageState state) {
    return PdfToImageViewModel(
      inputFilePath: state.inputFilePath,
      scope: state.scope,
      selection: state.selection,
      format: state.format,
      colorMode: state.colorMode,
      dpi: state.dpi,
      quality: state.quality,
      supportsQuality: state.supportsQuality,
      outputDirectory: state.outputDirectory,
      isSubmitting: state.isSubmitting,
      canConvert: state.canConvert,
    );
  }

  final String? inputFilePath;
  final PdfToImagePageScope scope;
  final String selection;
  final PdfImageFormat format;
  final PdfImageColorMode colorMode;
  final int dpi;
  final int quality;
  final bool supportsQuality;
  final String? outputDirectory;
  final bool isSubmitting;
  final bool canConvert;

  @override
  List<Object?> get props => [
    inputFilePath,
    scope,
    selection,
    format,
    colorMode,
    dpi,
    quality,
    supportsQuality,
    outputDirectory,
    isSubmitting,
    canConvert,
  ];
}
