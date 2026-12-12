import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/domain/domain.dart';

/// User-facing model for a single image added to the Image to PDF tool.
@immutable
class ImageToPdfToolInput extends Equatable {
  const ImageToPdfToolInput({required this.filePath});

  final String filePath;

  ImageToPdfToolInput copyWith({String? filePath}) {
    return ImageToPdfToolInput(filePath: filePath ?? this.filePath);
  }

  @override
  List<Object?> get props => [filePath];
}

extension ImageToPdfMapper on ImageToPdfToolInput {
  File get file => File(filePath);
}

extension ImageToPdfToolInputMapper on List<ImageToPdfToolInput> {
  /// Builds the engine input, keeping the order chosen by the user.
  ImageToPdfInput toImageToPdfInput({
    required ImageToPdfPageSize pageSize,
    required ImageToPdfOrientation orientation,
    required ImageToPdfFit fit,
    double margin = 10,
    int dpi = 150,
  }) {
    return ImageToPdfInput(
      images: [for (final input in this) input.file],
      pageSize: pageSize,
      orientation: orientation,
      fit: fit,
      margin: margin,
      dpi: dpi,
    );
  }
}
