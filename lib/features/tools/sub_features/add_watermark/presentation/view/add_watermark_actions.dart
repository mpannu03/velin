import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Add Watermark screen.
class AddWatermarkActions extends ToolActions {
  const AddWatermarkActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onPickWatermarkImage,
    required this.onClearWatermarkImage,
    required this.onTypeChanged,
    required this.onTextChanged,
    required this.onFontNameChanged,
    required this.onFontSizeChanged,
    required this.onColorHexChanged,
    required this.onOpacityChanged,
    required this.onRotationChanged,
    required this.onPositionChanged,
    required this.onXOffsetChanged,
    required this.onYOffsetChanged,
    required this.onImageWidthPercentChanged,
    required this.onLayerChanged,
    required this.onScopeChanged,
    required this.onSelectionChanged,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onApplyWatermark,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory AddWatermarkActions.of(
    AddWatermarkCubit cubit, {
    required VoidCallback onBack,
  }) {
    return AddWatermarkActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onPickWatermarkImage: cubit.pickWatermarkImage,
      onClearWatermarkImage: cubit.clearWatermarkImage,
      onTypeChanged: cubit.changeType,
      onTextChanged: cubit.updateText,
      onFontNameChanged: cubit.changeFontName,
      onFontSizeChanged: cubit.changeFontSize,
      onColorHexChanged: cubit.changeColorHex,
      onOpacityChanged: cubit.changeOpacity,
      onRotationChanged: cubit.changeRotation,
      onPositionChanged: cubit.changePosition,
      onXOffsetChanged: cubit.changeXOffset,
      onYOffsetChanged: cubit.changeYOffset,
      onImageWidthPercentChanged: cubit.changeImageWidthPercent,
      onLayerChanged: cubit.changeLayer,
      onScopeChanged: cubit.changeScope,
      onSelectionChanged: cubit.updateSelection,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onApplyWatermark: cubit.applyWatermark,
    );
  }

  final VoidCallback onPickFile;
  final VoidCallback onPickWatermarkImage;
  final VoidCallback onClearWatermarkImage;
  final ValueChanged<WatermarkType> onTypeChanged;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<String?> onFontNameChanged;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<String> onColorHexChanged;
  final ValueChanged<double> onOpacityChanged;
  final ValueChanged<double> onRotationChanged;
  final ValueChanged<WatermarkPosition> onPositionChanged;
  final ValueChanged<double> onXOffsetChanged;
  final ValueChanged<double> onYOffsetChanged;
  final ValueChanged<double> onImageWidthPercentChanged;
  final ValueChanged<WatermarkLayer> onLayerChanged;
  final ValueChanged<WatermarkPageScope> onScopeChanged;
  final ValueChanged<String> onSelectionChanged;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onApplyWatermark;
}
