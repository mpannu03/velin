import 'dart:io';

import 'package:velin/core/file/safe_file_writer.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/domain/pdf_to_image_input.dart';

/// Renders the pages of a PDF to image files.
abstract interface class PdfToImageEngine {
  /// Writes one image per selected page of `input.file` into
  /// [outputDirectory] and returns them.
  ///
  /// `input.dpi` must be 72, 150, 300 or 600 and `input.quality` 1 to 100.
  /// When some images already exist, [confirmOverwrite] decides whether to
  /// replace them; declining throws `CancelledFailure`, as does cancelling
  /// [context]. Progress is reported through [context].
  Future<List<File>> convert({
    required PdfToImageInput input,
    required Directory outputDirectory,
    TaskContext? context,
    OverwriteConfirmation? confirmOverwrite,
  });
}
