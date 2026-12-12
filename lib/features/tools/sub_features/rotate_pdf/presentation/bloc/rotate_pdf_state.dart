import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/copy_with/copy_with.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/presentation/bloc/rotate_pdf_tool_input.dart';

@immutable
class RotatePdfState extends Equatable {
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
    Object? inputFilePath = unset,
    RotatePdfDirection? direction,
    RotatePdfPageScope? scope,
    String? selection,
    Object? outputDirectory = unset,
    Object? outputFileName = unset,
    bool? isSubmitting,
  }) {
    return RotatePdfState(
      inputFilePath: copyNullable(inputFilePath, this.inputFilePath),
      direction: direction ?? this.direction,
      scope: scope ?? this.scope,
      selection: selection ?? this.selection,
      outputDirectory: copyNullable(outputDirectory, this.outputDirectory),
      outputFileName: copyNullable(outputFileName, this.outputFileName),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
    inputFilePath,
    direction,
    scope,
    selection,
    outputDirectory,
    outputFileName,
    isSubmitting,
  ];
}
