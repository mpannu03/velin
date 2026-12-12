import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/copy_with/copy_with.dart';
import 'package:velin/features/tools/sub_features/compress_pdf/presentation/bloc/compress_pdf_tool_input.dart';

@immutable
class CompressPdfState extends Equatable {
  const CompressPdfState({
    this.inputFilePath,
    this.outputDirectory,
    this.outputFileName,
    this.quality = 75,
    this.isSubmitting = false,
  });

  final String? inputFilePath;
  final String? outputDirectory;
  final String? outputFileName;

  /// Compression effort from 0 to 100. Higher values keep more quality.
  final int quality;

  final bool isSubmitting;

  bool get hasInputFile =>
      inputFilePath != null && inputFilePath!.trim().isNotEmpty;

  bool get hasValidOutputDirectory =>
      outputDirectory != null && outputDirectory!.trim().isNotEmpty;

  bool get hasValidOutputFileName =>
      outputFileName != null && outputFileName!.trim().isNotEmpty;

  bool get canCompress =>
      hasInputFile &&
      hasValidOutputDirectory &&
      hasValidOutputFileName &&
      !isSubmitting;

  /// The tool input for the current state.
  ///
  /// [outputDirectory] and [outputFileName] are joined here so the cubit and
  /// the view agree on the final path.
  CompressPdfToolInput get toolInput {
    final directory = outputDirectory!.trim().replaceFirst(
      RegExp(r'[/\\]+$'),
      '',
    );

    return CompressPdfToolInput(
      filePath: inputFilePath!.trim(),
      outputFilePath:
          '$directory${Platform.pathSeparator}'
          '${outputFileName!.trim()}',
      quality: quality,
    );
  }

  CompressPdfState copyWith({
    Object? inputFilePath = unset,
    Object? outputDirectory = unset,
    Object? outputFileName = unset,
    int? quality,
    bool? isSubmitting,
  }) {
    return CompressPdfState(
      inputFilePath: copyNullable(inputFilePath, this.inputFilePath),
      outputDirectory: copyNullable(outputDirectory, this.outputDirectory),
      outputFileName: copyNullable(outputFileName, this.outputFileName),
      quality: quality ?? this.quality,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
    inputFilePath,
    outputDirectory,
    outputFileName,
    quality,
    isSubmitting,
  ];
}
