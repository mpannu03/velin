import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// What the user can do on the Image to PDF screen.
class ImageToPdfActions extends ToolActions {
  const ImageToPdfActions({
    required super.task,
    required super.onBack,
    required this.onAddImages,
    required this.onRemoveImage,
    required this.onReorder,
    required this.onViewModeChanged,
    required this.onPageSizeChanged,
    required this.onOrientationChanged,
    required this.onFitChanged,
    required this.onOutputFileNameChanged,
    required this.onChooseOutputFolder,
    required this.onConvert,
  });

  /// The actions of [cubit]'s screen; [onBack] leaves it.
  factory ImageToPdfActions.of(
    ImageToPdfCubit cubit, {
    required VoidCallback onBack,
  }) {
    return ImageToPdfActions(
      task: cubit.task,
      onBack: onBack,
      onAddImages: cubit.pickImages,
      onRemoveImage: cubit.removeImage,
      onReorder: cubit.reorderImages,
      onViewModeChanged: cubit.changeViewMode,
      onPageSizeChanged: cubit.changePageSize,
      onOrientationChanged: cubit.changeOrientation,
      onFitChanged: cubit.changeFit,
      onOutputFileNameChanged: cubit.updateOutputFileName,
      onChooseOutputFolder: cubit.pickOutputDirectory,
      onConvert: cubit.convert,
    );
  }

  final VoidCallback onAddImages;
  final ValueChanged<int> onRemoveImage;
  final void Function(int oldIndex, int newIndex) onReorder;
  final ValueChanged<ImagePickerViewMode> onViewModeChanged;
  final ValueChanged<ImageToPdfPageSize> onPageSizeChanged;
  final ValueChanged<ImageToPdfOrientation> onOrientationChanged;
  final ValueChanged<ImageToPdfFit> onFitChanged;
  final ValueChanged<String> onOutputFileNameChanged;
  final VoidCallback onChooseOutputFolder;
  final VoidCallback onConvert;
}
