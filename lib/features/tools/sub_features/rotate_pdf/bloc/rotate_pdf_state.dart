import 'package:flutter/foundation.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/bloc/rotate_pdf_input.dart';

@immutable
class RotatePdfState {
  const RotatePdfState({
    this.inputFilePath,
    this.direction = RotatePdfDirection.clockwise90,
    this.scope = RotatePdfPageScope.allPages,
    this.selection = '',
    this.outputDirectory,
    this.outputFileName,
    this.isSubmitting = false,
  });

  final String? inputFilePath;
  final RotatePdfDirection direction;
  final RotatePdfPageScope scope;

  /// Raw page-selection text, e.g. `1-5, 8, last`.
  final String selection;

  final String? outputDirectory;
  final String? outputFileName;
  final bool isSubmitting;

  bool get hasInputFile =>
      inputFilePath != null && inputFilePath!.trim().isNotEmpty;

  bool get hasValidOutputDirectory =>
      outputDirectory != null && outputDirectory!.trim().isNotEmpty;

  bool get hasValidOutputFileName =>
      outputFileName != null && outputFileName!.trim().isNotEmpty;

  bool get hasValidSelection => selection.trim().isNotEmpty;

  bool get hasValidScopeConfig => !scope.requiresSelection || hasValidSelection;

  bool get canRotate =>
      hasInputFile &&
      hasValidScopeConfig &&
      hasValidOutputDirectory &&
      hasValidOutputFileName &&
      !isSubmitting;

  RotatePdfState copyWith({
    Object? inputFilePath = _unset,
    RotatePdfDirection? direction,
    RotatePdfPageScope? scope,
    String? selection,
    Object? outputDirectory = _unset,
    Object? outputFileName = _unset,
    bool? isSubmitting,
  }) {
    return RotatePdfState(
      inputFilePath: identical(inputFilePath, _unset)
          ? this.inputFilePath
          : inputFilePath as String?,
      direction: direction ?? this.direction,
      scope: scope ?? this.scope,
      selection: selection ?? this.selection,
      outputDirectory: identical(outputDirectory, _unset)
          ? this.outputDirectory
          : outputDirectory as String?,
      outputFileName: identical(outputFileName, _unset)
          ? this.outputFileName
          : outputFileName as String?,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  bool operator ==(covariant RotatePdfState other) {
    if (identical(this, other)) return true;

    return other.inputFilePath == inputFilePath &&
        other.direction == direction &&
        other.scope == scope &&
        other.selection == selection &&
        other.outputDirectory == outputDirectory &&
        other.outputFileName == outputFileName &&
        other.isSubmitting == isSubmitting;
  }

  @override
  int get hashCode {
    return inputFilePath.hashCode ^
        direction.hashCode ^
        scope.hashCode ^
        selection.hashCode ^
        outputDirectory.hashCode ^
        outputFileName.hashCode ^
        isSubmitting.hashCode;
  }
}

const _unset = Object();
