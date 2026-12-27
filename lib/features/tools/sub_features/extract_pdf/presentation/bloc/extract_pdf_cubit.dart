import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/bloc/tool_file_input.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/extract_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/extract_pdf/presentation/bloc/extract_pdf_state.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/utils/utils.dart';

class ExtractPdfCubit extends Cubit<ExtractPdfState>
    with ToolTaskRunner<ExtractPdfState>
    implements ToolFileInput {
  ExtractPdfCubit({
    required this._filePicker,
    required this._extractPdfEngine,
    required this._taskManager,
    required this._appEffectController,
  }) : super(const ExtractPdfState());

  final DocumentFilePicker _filePicker;
  final TaskManager _taskManager;
  final AppEffectController _appEffectController;

  @override
  DocumentFilePicker get filePicker => _filePicker;

  @override
  TaskManager get taskManager => _taskManager;

  @override
  AppEffectController get appEffectController => _appEffectController;

  final ExtractPdfEngine _extractPdfEngine;

  Future<void> pickFile() async {
    final filePath = await pickSingleFile(const ['pdf']);

    if (filePath != null && !isClosed) openFile(filePath);
  }

  @override
  void openFile(String filePath) {
    emit(
      state.copyWith(
        filePath: filePath,
        outputDirectory:
            state.outputDirectory ?? directoryWithTrailingSeparator(filePath),
        outputFileName: '${fileNameFromPath(filePath)}_extracted.pdf',
      ),
    );
  }

  void updateSelection(String? pageSelection) {
    emit(state.copyWith(pageSelection: pageSelection));
  }

  Future<void> pickOutputDirectory() async {
    final directoryPath = await pickDirectory();

    if (directoryPath == null || isClosed) {
      return;
    }

    emit(state.copyWith(outputDirectory: directoryPath));
  }

  Future<void> extract() async {
    if (state.isSubmitting) {
      return;
    }

    if (!_validateInputs()) {
      return;
    }

    final PageSelection pageSelection;

    try {
      pageSelection = const PageSelectionParser().parse(
        state.pageSelection ?? '',
      );
    } on PageSelectionError {
      notifyWarning((l10n) => l10n.toolsExtractSelectionInvalid);
      return;
    }

    final inputFile = File(state.filePath!);
    final outputFile = File(
      joinOutputPath(state.outputDirectory!, state.outputFileName!),
    );

    if (!await confirmOverwrite(outputFile) || isClosed) {
      return;
    }

    emit(state.copyWith(isSubmitting: true));

    await runToolTask(
      taskName: 'extract-pdf',
      operation: (context) => _extractPdfEngine.extract(
        inputFile: inputFile,
        selection: pageSelection,
        outputFile: outputFile,
        context: context,
      ),
      successMessage: () =>
          (l10n) => l10n.toolsExtractSuccess,
      failureMessage: (l10n) => l10n.toolsExtractFailed,
    );

    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
  }

  bool _validateInputs() {
    if (!state.hasValidInputFilePath) {
      notifyWarning((l10n) => l10n.toolsExtractWarningNoFile);
      return false;
    }

    if (!state.hasValidOutputDirectory) {
      notifyWarning((l10n) => l10n.toolsExtractWarningNoFolder);
      return false;
    }

    if (!state.hasValidOutputFileName) {
      notifyWarning((l10n) => l10n.toolsExtractWarningNoFileName);
      return false;
    }

    return true;
  }

  void updateOutputFileName(String? outputFileName) {
    final fileName = normalizePdfFileName(outputFileName ?? '');
    emit(state.copyWith(outputFileName: fileName));
  }
}
