import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Image to PDF screen shows. Data only; its callbacks are in
/// `ImageToPdfActions`.
class ImageToPdfViewModel extends Equatable {
  const ImageToPdfViewModel({
    required this.inputs,
    required this.viewMode,
    required this.pageSize,
    required this.orientation,
    required this.fit,
    required this.outputFileName,
    required this.outputDirectory,
    required this.isSubmitting,
    required this.canConvert,
  });

  factory ImageToPdfViewModel.fromState(ImageToPdfState state) {
    return ImageToPdfViewModel(
      inputs: state.inputs,
      viewMode: state.viewMode,
      pageSize: state.pageSize,
      orientation: state.orientation,
      fit: state.fit,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      isSubmitting: state.isSubmitting,
      canConvert: state.canConvert,
    );
  }

  final List<ImageToPdfToolInput> inputs;
  final ImagePickerViewMode viewMode;
  final ImageToPdfPageSize pageSize;
  final ImageToPdfOrientation orientation;
  final ImageToPdfFit fit;
  final String outputFileName;
  final String? outputDirectory;
  final bool isSubmitting;
  final bool canConvert;

  @override
  List<Object?> get props => [
    inputs,
    viewMode,
    pageSize,
    orientation,
    fit,
    outputFileName,
    outputDirectory,
    isSubmitting,
    canConvert,
  ];
}
