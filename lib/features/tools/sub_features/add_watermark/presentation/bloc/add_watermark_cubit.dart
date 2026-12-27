import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/bloc/tool_file_input.dart';
import 'package:velin/features/tools/bloc/tool_task_runner.dart';
import 'package:velin/features/tools/sub_features/add_watermark/domain/domain.dart';
import 'package:velin/features/tools/sub_features/add_watermark/presentation/bloc/add_watermark_state.dart';
import 'package:velin/features/tools/sub_features/add_watermark/presentation/bloc/add_watermark_tool_input.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/utils/utils.dart';

class AddWatermarkCubit extends Cubit<AddWatermarkState>
    with ToolTaskRunner<AddWatermarkState>
    implements ToolFileInput {
  AddWatermarkCubit({
    required this._filePicker,
    required this._addWatermarkEngine,
    required this._taskManager,
    required this._appEffectController,
  }) : super(const AddWatermarkState());

  final DocumentFilePicker _filePicker;
  final TaskManager _taskManager;
  final AppEffectController _appEffectController;

  @override
  DocumentFilePicker get filePicker => _filePicker;

  @override
  TaskManager get taskManager => _taskManager;

  @override
  AppEffectController get appEffectController => _appEffectController;

  final AddWatermarkEngine _addWatermarkEngine;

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
        outputFileName: '${fileNameFromPath(filePath)}_watermarked.pdf',
      ),
    );
  }

  Future<void> pickWatermarkImage() async {
    final filePath = await pickSingleFile(
      AddWatermarkToolInput.supportedImageExtensions,
    );

    if (filePath == null || isClosed) {
      return;
    }

    emit(state.copyWith(imageFilePath: filePath));
  }

  void clearWatermarkImage() {
    emit(state.copyWith(imageFilePath: null));
  }

  void changeType(WatermarkType type) {
    if (type == state.type) {
      return;
    }

    emit(state.copyWith(type: type));
  }

  void updateText(String text) {
    if (text == state.text) {
      return;
    }

    emit(state.copyWith(text: text));
  }

  void changeFontName(String? fontName) {
    if (fontName == state.fontName) {
      return;
    }

    emit(state.copyWith(fontName: fontName));
  }

  void changeFontSize(double fontSize) {
    final clamped = fontSize.clamp(
      AddWatermarkToolInput.minFontSize.toDouble(),
      AddWatermarkToolInput.maxFontSize.toDouble(),
    );

    if (clamped == state.fontSize) {
      return;
    }

    emit(state.copyWith(fontSize: clamped));
  }

  /// Accepts `#RRGGBB` and bare `RRGGBB`; anything else is rejected with a
  /// warning so the tool stays disabled rather than failing on submit.
  void changeColorHex(String value) {
    final normalized = value.trim();

    if (normalized == state.colorHex) {
      return;
    }

    if (!isHexColor(normalized)) {
      notifyWarning((l10n) => l10n.toolsWatermarkWarningInvalidColor);
      return;
    }

    emit(state.copyWith(colorHex: '#${normalizeHexColor(normalized)}'));
  }

  void changeOpacity(double opacity) {
    final clamped = opacity.clamp(
      AddWatermarkToolInput.minOpacity,
      AddWatermarkToolInput.maxOpacity,
    );

    if (clamped == state.opacity) {
      return;
    }

    emit(state.copyWith(opacity: clamped));
  }

  void changeRotation(double rotation) {
    final clamped = rotation.clamp(
      AddWatermarkToolInput.minRotation,
      AddWatermarkToolInput.maxRotation,
    );

    if (clamped == state.rotation) {
      return;
    }

    emit(state.copyWith(rotation: clamped));
  }

  void changePosition(WatermarkPosition position) {
    if (position == state.position) {
      return;
    }

    emit(state.copyWith(position: position));
  }

  void changeXOffset(double offset) {
    final clamped = offset.clamp(
      AddWatermarkToolInput.minOffset,
      AddWatermarkToolInput.maxOffset,
    );

    if (clamped == state.xOffset) {
      return;
    }

    emit(state.copyWith(xOffset: clamped));
  }

  void changeYOffset(double offset) {
    final clamped = offset.clamp(
      AddWatermarkToolInput.minOffset,
      AddWatermarkToolInput.maxOffset,
    );

    if (clamped == state.yOffset) {
      return;
    }

    emit(state.copyWith(yOffset: clamped));
  }

  void changeImageWidthPercent(double percent) {
    final clamped = percent.clamp(
      AddWatermarkToolInput.minImageWidthPercent,
      AddWatermarkToolInput.maxImageWidthPercent,
    );

    if (clamped == state.imageWidthPercent) {
      return;
    }

    emit(state.copyWith(imageWidthPercent: clamped));
  }

  void changeLayer(WatermarkLayer layer) {
    if (layer == state.layer) {
      return;
    }

    emit(state.copyWith(layer: layer));
  }

  void changeScope(WatermarkPageScope scope) {
    if (scope == state.scope) {
      return;
    }

    emit(state.copyWith(scope: scope));
  }

  void updateSelection(String selection) {
    emit(state.copyWith(selection: selection));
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

  Future<void> applyWatermark() async {
    if (state.isSubmitting) {
      return;
    }

    if (!_validateInputs()) {
      return;
    }

    final AddWatermarkInput engineInput;

    try {
      engineInput = state.toolInput.toAddWatermarkInput();
    } on PageSelectionError {
      notifyWarning((l10n) => l10n.toolsWatermarkSelectionInvalid);
      return;
    }

    if (!await confirmOverwrite(engineInput.outputFile) || isClosed) {
      return;
    }

    emit(state.copyWith(isSubmitting: true));

    await runToolTask(
      taskName: 'add-watermark',
      operation: (context) => _addWatermarkEngine.addWatermark(
        input: engineInput,
        context: context,
      ),
      successMessage: () =>
          (l10n) => l10n.toolsWatermarkSuccess,
      failureMessage: (l10n) => l10n.toolsWatermarkFailed,
    );

    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
  }

  bool _validateInputs() {
    if (!state.hasInputFile) {
      notifyWarning((l10n) => l10n.toolsWatermarkWarningNoFile);
      return false;
    }

    if (!state.hasWatermarkContent) {
      final isText = state.type == WatermarkType.text;
      notifyWarning(
        (l10n) => isText
            ? l10n.toolsWatermarkWarningNoText
            : l10n.toolsWatermarkWarningNoImage,
      );
      return false;
    }

    if (!state.hasValidColor) {
      notifyWarning((l10n) => l10n.toolsWatermarkWarningInvalidColor);
      return false;
    }

    if (!state.hasValidScopeConfig) {
      notifyWarning((l10n) => l10n.toolsWatermarkWarningNoSelection);
      return false;
    }

    if (!state.hasValidOutputDirectory) {
      notifyWarning((l10n) => l10n.toolsWatermarkWarningNoFolder);
      return false;
    }

    if (!state.hasValidOutputFileName) {
      notifyWarning((l10n) => l10n.toolsWatermarkWarningNoFileName);
      return false;
    }

    return true;
  }
}
