import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/features/tools/bloc/tool_file_input.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/presentation/bloc/decrypt_pdf_state.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/presentation/bloc/decrypt_pdf_tool_input.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/utils/utils.dart';

class DecryptPdfCubit extends Cubit<DecryptPdfState>
    with ToolTaskRunner<DecryptPdfState>
    implements ToolFileInput {
  DecryptPdfCubit({
    required this._filePicker,
    required this._decryptPdfEngine,
    required this._taskManager,
    required this._appEffectController,
  }) : super(const DecryptPdfState());

  final DocumentFilePicker _filePicker;
  final TaskManager _taskManager;
  final AppEffectController _appEffectController;

  @override
  DocumentFilePicker get filePicker => _filePicker;

  @override
  TaskManager get taskManager => _taskManager;

  @override
  AppEffectController get appEffectController => _appEffectController;

  final DecryptPdfEngine _decryptPdfEngine;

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
        outputFileName: '${fileNameFromPath(filePath)}_unlocked.pdf',
      ),
    );
  }

  void updatePassword(String? password) {
    emit(state.copyWith(password: password ?? ''));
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

  Future<void> unlock() async {
    if (state.isSubmitting) {
      return;
    }

    if (!_validateInputs()) {
      return;
    }

    final engineInput = state.toolInput.toDecryptPdfInput();

    if (!await confirmOverwrite(engineInput.outputFile) || isClosed) {
      return;
    }

    emit(state.copyWith(isSubmitting: true));

    await runToolTask(
      taskName: 'decrypt-pdf',
      operation: (context) =>
          _decryptPdfEngine.decrypt(engineInput, context: context),
      successMessage: () =>
          (l10n) => l10n.toolsUnlockSuccess,
      failureMessage: (l10n) => l10n.toolsUnlockFailed,
      describeFailure: (failure) => switch (failure) {
        // The password opened neither the user nor the owner door. The user
        // can almost always fix this by retyping it.
        PasswordRequiredFailure() ||
        WrongPasswordFailure() => (l10n) => l10n.toolsUnlockWrongPassword,
        DocumentNotEncryptedFailure() => (l10n) => l10n.toolsUnlockNotEncrypted,
        _ => null,
      },
    );

    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
  }

  bool _validateInputs() {
    if (!state.hasInputFile) {
      notifyWarning((l10n) => l10n.toolsUnlockWarningNoFile);
      return false;
    }

    if (!state.hasValidOutputDirectory) {
      notifyWarning((l10n) => l10n.toolsUnlockWarningNoFolder);
      return false;
    }

    if (!state.hasValidOutputFileName) {
      notifyWarning((l10n) => l10n.toolsUnlockWarningNoFileName);
      return false;
    }

    return true;
  }
}
