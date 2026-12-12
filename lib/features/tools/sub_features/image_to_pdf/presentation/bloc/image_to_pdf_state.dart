import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/copy_with/copy_with.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/presentation/bloc/image_to_pdf_tool_input.dart';
import 'package:velin/features/tools/widgets/widgets.dart';

@immutable
class ImageToPdfState extends Equatable {
  const ImageToPdfState({
    this.inputs = const [],
    this.viewMode = ImagePickerViewMode.list,
    this.pageSize = ImageToPdfPageSize.auto,
    this.orientation = ImageToPdfOrientation.auto,
    this.fit = ImageToPdfFit.contain,
    this.outputFileName = 'images.pdf',
    this.outputDirectory,
    this.isSubmitting = false,
  });

  final List<ImageToPdfToolInput> inputs;

  /// Whether the picker shows the images as a list or as a grid.
  final ImagePickerViewMode viewMode;

  final ImageToPdfPageSize pageSize;
  final ImageToPdfOrientation orientation;
  final ImageToPdfFit fit;

  final String outputFileName;
  final String? outputDirectory;
  final bool isSubmitting;

  bool get hasImages => inputs.isNotEmpty;

  bool get hasValidOutputDirectory =>
      outputDirectory != null && outputDirectory!.trim().isNotEmpty;

  bool get hasValidOutputFileName => outputFileName.trim().isNotEmpty;

  bool get canConvert =>
      hasImages &&
      hasValidOutputFileName &&
      hasValidOutputDirectory &&
      !isSubmitting;

  ImageToPdfState copyWith({
    List<ImageToPdfToolInput>? inputs,
    ImagePickerViewMode? viewMode,
    ImageToPdfPageSize? pageSize,
    ImageToPdfOrientation? orientation,
    ImageToPdfFit? fit,
    String? outputFileName,
    Object? outputDirectory = unset,
    bool? isSubmitting,
  }) {
    return ImageToPdfState(
      inputs: inputs ?? this.inputs,
      viewMode: viewMode ?? this.viewMode,
      pageSize: pageSize ?? this.pageSize,
      orientation: orientation ?? this.orientation,
      fit: fit ?? this.fit,
      outputFileName: outputFileName ?? this.outputFileName,
      outputDirectory: copyNullable(outputDirectory, this.outputDirectory),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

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
  ];
}
