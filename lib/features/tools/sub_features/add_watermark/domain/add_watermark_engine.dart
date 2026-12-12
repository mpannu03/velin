import 'dart:io';

import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/add_watermark/domain/add_watermark_input.dart';

/// Stamps a text or image watermark on the pages of a PDF.
abstract interface class AddWatermarkEngine {
  /// Writes `input.file` with the watermark on the selected pages to
  /// `input.outputFile` and returns it.
  ///
  /// Throws `InvalidImageFailure` for an image watermark it cannot read,
  /// `OutputSameAsInputFailure` when the output is the input, and
  /// `CancelledFailure` when [context] is cancelled.
  Future<File> addWatermark({
    required AddWatermarkInput input,
    TaskContext? context,
  });
}
