import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/copy_with/copy_with.dart';

@immutable
class ExtractPdfState extends Equatable {
  const ExtractPdfState({
    this.filePath,
    this.pageSelection,
    this.outputDirectory,
    this.outputFileName,
    this.isSubmitting = false,
  });

  final String? filePath;
  final String? pageSelection;
  final String? outputDirectory;
  final String? outputFileName;
  final bool isSubmitting;

  bool get hasValidInputFilePath => filePath != null && filePath!.isNotEmpty;

  bool get hasValidOutputDirectory =>
      outputDirectory != null && outputDirectory!.isNotEmpty;

  bool get hasValidOutputFileName =>
      outputFileName != null && outputFileName!.trim().isNotEmpty;

  bool get canExtract =>
      hasValidInputFilePath &&
      hasValidOutputDirectory &&
      hasValidOutputFileName;

  ExtractPdfState copyWith({
    Object? filePath = unset,
    Object? pageSelection = unset,
    Object? outputDirectory = unset,
    Object? outputFileName = unset,
    bool? isSubmitting,
  }) {
    return ExtractPdfState(
      filePath: copyNullable(filePath, this.filePath),
      pageSelection: copyNullable(pageSelection, this.pageSelection),
      outputDirectory: copyNullable(outputDirectory, this.outputDirectory),
      outputFileName: copyNullable(outputFileName, this.outputFileName),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
    filePath,
    pageSelection,
    outputDirectory,
    outputFileName,
    isSubmitting,
  ];
}
