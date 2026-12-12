import 'dart:io';

import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/core/task/task_context.dart';

/// Rotates pages of a PDF into a new file.
abstract interface class RotatePdfEngine {
  /// Writes [inputFile] to [outputFile] with the pages in [selection] (all
  /// pages when null) turned clockwise by [degrees]: 90, 180 or 270.
  ///
  /// Throws `InvalidPageSelectionFailure` when [selection] names a page
  /// beyond the document, `OutputSameAsInputFailure` when [outputFile] is
  /// [inputFile], and `CancelledFailure` when [context] is cancelled.
  Future<File> rotate({
    required File inputFile,
    required File outputFile,
    required int degrees,
    PageSelection? selection,
    TaskContext? context,
  });
}
