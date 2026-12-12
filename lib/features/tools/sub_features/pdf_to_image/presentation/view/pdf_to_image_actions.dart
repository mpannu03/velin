import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the PDF to Image screen.
class PdfToImageActions extends ToolActions {
  const PdfToImageActions({
    required super.task,
    required super.onBack,
    required this.onPickFile,
    required this.onScopeChanged,
    required this.onSelectionChanged,
    required this.onFormatChanged,
    required this.onColorModeChanged,
    required this.onDpiChanged,
    required this.onQualityChanged,
    required this.onChooseOutputFolder,
    required this.onConvert,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory PdfToImageActions.of(
    PdfToImageCubit cubit, {
    required VoidCallback onBack,
  }) {
    return PdfToImageActions(
      task: cubit.task,
      onBack: onBack,
      onPickFile: cubit.pickFile,
      onScopeChanged: cubit.changeScope,
      onSelectionChanged: cubit.updateSelection,
      onFormatChanged: cubit.changeFormat,
      onColorModeChanged: cubit.changeColorMode,
      onDpiChanged: cubit.changeDpi,
      onQualityChanged: cubit.changeQuality,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onConvert: cubit.convert,
    );
  }

  final VoidCallback onPickFile;
  final ValueChanged<PdfToImagePageScope> onScopeChanged;
  final ValueChanged<String> onSelectionChanged;
  final ValueChanged<PdfImageFormat> onFormatChanged;
  final ValueChanged<PdfImageColorMode> onColorModeChanged;
  final ValueChanged<int> onDpiChanged;
  final ValueChanged<int> onQualityChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onConvert;
}
