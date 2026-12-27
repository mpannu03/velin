import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/bloc/tool_file_input.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/presentation/bloc/rotate_pdf_state.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/presentation/bloc/rotate_pdf_tool_input.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/utils/utils.dart';

class RotatePdfCubit extends Cubit<RotatePdfState>
    with ToolTaskRunner<RotatePdfState>
    implements ToolFileInput {
  RotatePdfCubit({
    required this._filePicker,
    required this._rotatePdfEngine,
    required this._taskManager,
    required this._appEffectController,
  }) : super(const RotatePdfState());

  final DocumentFilePicker _filePicker;
  final TaskManager _taskManager;
  final AppEffectController _appEffectController;

  @override
  DocumentFilePicker get filePicker => _filePicker;

  @override
  TaskManager get taskManager => _taskManager;

  @override
  AppEffectController get appEffectController => _appEffectController;

  final RotatePdfEngine _rotatePdfEngine;

  Future<void> pickFile() async {
    final filePath = await pickSingleFile(const ['pdf']);

    if (filePath != null && !isClosed) openFile(filePath);
  }

  @override
  void openFile(String filePath) {
    emit(
      state.copyWith(
        inputFilePath: filePath,
        outputDirectory:
            state.outputDirectory ?? directoryWithTrailingSeparator(filePath),
        outputFileName: '${fileNameFromPath(filePath)}_rotated.pdf',
      ),
    );
  }

  void changeDirection(RotatePdfDirection direction) {
    if (direction == state.direction) {
      return;
    }

    emit(state.copyWith(direction: direction));
  }

  void changeScope(RotatePdfPageScope scope) {
    if (scope == state.scope) {
      return;
    }

    emit(state.copyWith(scope: scope));
  }

  void updateSelection(String? selection) {
    emit(state.copyWith(selection: selection ?? ''));
  }

  void updateOutputFileName(String? outputFileName) {
    emit(
      state.copyWith(
        outputFileName: normalizePdfFileName(outputFileName ?? ''),
      ),
    );
  }

  Future<void> pickOutputDirectory() async {
    final directoryPath = await pickDirectory();

    if (directoryPath == null || isClosed) {
      return;
    }

    emit(state.copyWith(outputDirectory: directoryPath));
  }

  Future<void> rotate() async {
    if (state.isSubmitting) {
      return;
    }

    if (!_validateInputs()) {
      return;
    }

    final input = RotatePdfToolInput(
      filePath: state.inputFilePath!,
      direction: state.direction,
      scope: state.scope,
      selection: state.selection,
    );

    final PageSelection? pageSelection;

    try {
      pageSelection = input.parsedSelection;
    } on PageSelectionError {
      notifyWarning((l10n) => l10n.toolsRotateSelectionInvalid);
      return;
    }

    final inputFile = File(state.inputFilePath!.trim());
    final outputFile = File(
      joinOutputPath(state.outputDirectory!, state.outputFileName!),
    );

    if (!await confirmOverwrite(outputFile) || isClosed) {
      return;
    }

    emit(state.copyWith(isSubmitting: true));

    await runToolTask(
      taskName: 'rotate-pdf',
      operation: (context) => _rotatePdfEngine.rotate(
        inputFile: inputFile,
        outputFile: outputFile,
        degrees: input.direction.degrees,
        selection: pageSelection,
        context: context,
      ),
      successMessage: () =>
          (l10n) => l10n.toolsRotateSuccess,
      failureMessage: (l10n) => l10n.toolsRotateFailed,
    );

    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
  }

  bool _validateInputs() {
    if (!state.hasInputFile) {
      notifyWarning((l10n) => l10n.toolsRotateWarningNoFile);
      return false;
    }

    if (!state.hasValidOutputDirectory) {
      notifyWarning((l10n) => l10n.toolsRotateWarningNoFolder);
      return false;
    }

    if (!state.hasValidOutputFileName) {
      notifyWarning((l10n) => l10n.toolsRotateWarningNoFileName);
      return false;
    }

    if (state.scope.requiresSelection && !state.hasValidSelection) {
      notifyWarning((l10n) => l10n.toolsRotateWarningNoSelection);
      return false;
    }

    return true;
  }
}
