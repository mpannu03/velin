import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/copy_with/copy_with.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/models/merge_pdf_tool_input.dart';

@immutable
class MergePdfState extends Equatable {
  const MergePdfState({
    this.inputs = const [],
    this.outputFileName = 'merged.pdf',
    this.outputDirectory,
    this.isSubmitting = false,
  });

  final List<MergePdfToolInput> inputs;
  final String outputFileName;
  final String? outputDirectory;
  final bool isSubmitting;

  bool get hasInputFiles => inputs.isNotEmpty;

  bool get hasValidOutputDirectory =>
      outputDirectory != null && outputDirectory!.trim().isNotEmpty;

  bool get hasValidOutputFileName => outputFileName.trim().isNotEmpty;

  /// Pages the merged file will have, or `null` while a file's pages are not
  /// known.
  int? get totalPages {
    var total = 0;
    for (final input in inputs) {
      final pages = input.pages;
      if (pages == null) return null;
      total += pages.length;
    }
    return total;
  }

  bool get canMerge =>
      hasInputFiles &&
      totalPages != 0 &&
      hasValidOutputFileName &&
      hasValidOutputDirectory &&
      !isSubmitting;

  MergePdfState copyWith({
    List<MergePdfToolInput>? inputs,
    String? outputFileName,
    Object? outputDirectory = unset,
    bool? isSubmitting,
  }) {
    return MergePdfState(
      inputs: inputs ?? this.inputs,
      outputFileName: outputFileName ?? this.outputFileName,
      outputDirectory: copyNullable(outputDirectory, this.outputDirectory),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
    inputs,
    outputFileName,
    outputDirectory,
    isSubmitting,
  ];
}
