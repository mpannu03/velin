import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Add Watermark screen shows. Data only; its callbacks are in
/// `AddWatermarkActions`.
class AddWatermarkViewModel extends Equatable {
  const AddWatermarkViewModel({
    required this.inputFilePath,
    required this.outputFileName,
    required this.outputDirectory,
    required this.type,
    required this.text,
    required this.imageFilePath,
    required this.fontName,
    required this.fontSize,
    required this.colorHex,
    required this.opacity,
    required this.rotation,
    required this.position,
    required this.xOffset,
    required this.yOffset,
    required this.imageWidthPercent,
    required this.layer,
    required this.scope,
    required this.selection,
    required this.isSubmitting,
    required this.canApplyWatermark,
  });

  factory AddWatermarkViewModel.fromState(AddWatermarkState state) {
    return AddWatermarkViewModel(
      inputFilePath: state.inputFilePath,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      type: state.type,
      text: state.text,
      imageFilePath: state.imageFilePath,
      fontName: state.fontName,
      fontSize: state.fontSize,
      colorHex: state.colorHex,
      opacity: state.opacity,
      rotation: state.rotation,
      position: state.position,
      xOffset: state.xOffset,
      yOffset: state.yOffset,
      imageWidthPercent: state.imageWidthPercent,
      layer: state.layer,
      scope: state.scope,
      selection: state.selection,
      isSubmitting: state.isSubmitting,
      canApplyWatermark: state.canApplyWatermark,
    );
  }

  final String? inputFilePath;
  final String? outputFileName;
  final String? outputDirectory;
  final WatermarkType type;
  final String text;
  final String? imageFilePath;
  final String? fontName;
  final double fontSize;
  final String colorHex;
  final double opacity;
  final double rotation;
  final WatermarkPosition position;
  final double xOffset;
  final double yOffset;
  final double imageWidthPercent;
  final WatermarkLayer layer;
  final WatermarkPageScope scope;
  final String selection;
  final bool isSubmitting;
  final bool canApplyWatermark;

  @override
  List<Object?> get props => [
    inputFilePath,
    outputFileName,
    outputDirectory,
    type,
    text,
    imageFilePath,
    fontName,
    fontSize,
    colorHex,
    opacity,
    rotation,
    position,
    xOffset,
    yOffset,
    imageWidthPercent,
    layer,
    scope,
    selection,
    isSubmitting,
    canApplyWatermark,
  ];
}
