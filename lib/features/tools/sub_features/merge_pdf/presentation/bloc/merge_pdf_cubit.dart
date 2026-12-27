import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/bloc/tool_file_input.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/models/merge_pdf_tool_input.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/presentation/bloc/merge_pdf_state.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/utils/utils.dart';

class MergePdfCubit extends Cubit<MergePdfState>
    with ToolTaskRunner<MergePdfState>
    implements ToolFileInput {
  MergePdfCubit({
    required this._filePicker,
    required this._mergePdfEngine,
    required this._taskManager,
    required this._appEffectController,
  }) : super(const MergePdfState());

  final DocumentFilePicker _filePicker;
  final TaskManager _taskManager;
  final AppEffectController _appEffectController;

  @override
  DocumentFilePicker get filePicker => _filePicker;

  @override
  TaskManager get taskManager => _taskManager;

  @override
  AppEffectController get appEffectController => _appEffectController;

  final MergePdfEngine _mergePdfEngine;

  Future<void> pickFiles() async {
    final filePaths = await pickMultipleFiles(const ['pdf']);

    if (filePaths.isEmpty || isClosed) {
      return;
    }

    _addFiles(filePaths);
  }

  @override
  void openFile(String filePath) => _addFiles([filePath]);

  void _addFiles(List<String> filePaths) {
    emit(
      state.copyWith(
        inputs: [
          ...state.inputs,
          for (final filePath in filePaths)
            MergePdfToolInput(filePath: filePath),
        ],
        outputDirectory:
            state.outputDirectory ??
            directoryWithTrailingSeparator(filePaths.first),
      ),
    );
  }

  void removeFile(int index) {
    final inputs = [...state.inputs]..removeAt(index);

    emit(state.copyWith(inputs: inputs));
  }

  void reorderFiles(int oldIndex, int newIndex) {
    final inputs = [...state.inputs];

    final input = inputs.removeAt(oldIndex);
    inputs.insert(newIndex, input);

    emit(state.copyWith(inputs: inputs));
  }

  /// The pages typed for a file.
  void updatePageSelection(int index, String value) {
    _updateInput(index, (input) => input.withSelectionText(value));
  }

  /// Leaves [page] of a file out, or takes it back in.
  void togglePage(int index, int page) {
    _updateInput(index, (input) => input.togglePage(page));
  }

  void _updateInput(
    int index,
    MergePdfToolInput Function(MergePdfToolInput input) update,
  ) {
    final inputs = [...state.inputs];
    inputs[index] = update(inputs[index]);

    emit(state.copyWith(inputs: inputs));
  }

  /// Told by the screen once it has opened [filePath] for its previews, so
  /// the file is not opened a second time just to count its pages.
  void setPageCount(String filePath, int pageCount) {
    if (isClosed) return;

    emit(
      state.copyWith(
        inputs: [
          for (final input in state.inputs)
            if (input.filePath == filePath)
              input.copyWith(pageCount: pageCount)
            else
              input,
        ],
      ),
    );
  }

  void updateOutputFileName(String value) {
    final fileName = normalizePdfFileName(value);
    emit(state.copyWith(outputFileName: fileName));
  }

  Future<void> pickOutputDirectory() async {
    final directoryPath = await pickDirectory();

    if (directoryPath == null || isClosed) {
      return;
    }

    emit(state.copyWith(outputDirectory: directoryPath));
  }

  Future<void> merge() async {
    if (state.isSubmitting) {
      return;
    }

    // Resolve everything from the current state *now*: the task may sit in
    // the queue while the user keeps editing the list.
    final engineInputs = _validateAndBuildInputs();

    if (engineInputs == null) {
      return;
    }

    final outputFile = File(
      joinOutputPath(state.outputDirectory!, state.outputFileName),
    );

    if (!await confirmOverwrite(outputFile) || isClosed) {
      return;
    }

    emit(state.copyWith(isSubmitting: true));

    await runToolTask(
      taskName: 'merge-pdf',
      operation: (context) => _mergePdfEngine.merge(
        inputs: engineInputs,
        outputFile: outputFile,
        context: context,
      ),
      successMessage: () =>
          (l10n) => l10n.toolsMergeSuccess,
      failureMessage: (l10n) => l10n.toolsMergeFailed,
    );

    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
  }

  List<MergePdfInput>? _validateAndBuildInputs() {
    if (!state.hasInputFiles) {
      notifyWarning((l10n) => l10n.toolsMergeWarningNoFiles);
      return null;
    }

    if (!state.hasValidOutputDirectory) {
      notifyWarning((l10n) => l10n.toolsMergeWarningNoFolder);
      return null;
    }

    if (!state.hasValidOutputFileName) {
      notifyWarning((l10n) => l10n.toolsMergeWarningNoFileName);
      return null;
    }

    if (state.totalPages == 0) {
      notifyWarning((l10n) => l10n.toolsMergeWarningNoPages);
      return null;
    }

    final engineInputs = <MergePdfInput>[];

    for (final input in state.inputs) {
      if (input.isLeftOut) continue;

      try {
        engineInputs.add(input.toPdfInput());
      } on PageSelectionError {
        final fileName = p.basename(input.filePath);
        notifyError((l10n) => l10n.toolsMergePageSelectionInvalid(fileName));
        return null;
      }
    }

    return engineInputs;
  }
}
