import 'dart:io';

import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/domain/image_to_pdf_input.dart';

/// Turns images into a PDF, one page per image.
abstract interface class ImageToPdfEngine {
  /// Writes a PDF of `input.images`, in order, to [outputFile] and returns
  /// it.
  ///
  /// Throws `InvalidImageFailure` for an image it cannot read, and
  /// `CancelledFailure` when [context] is cancelled.
  Future<File> convert({
    required ImageToPdfInput input,
    required File outputFile,
    TaskContext? context,
  });
}
