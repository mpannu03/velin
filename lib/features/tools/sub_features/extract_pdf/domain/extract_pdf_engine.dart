import 'dart:io';

import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/core/task/task_context.dart';

/// Copies some pages of a PDF into a new file.
abstract interface class ExtractPdfEngine {
  /// Writes the pages of [inputFile] named by [selection], in that order, to
  /// [outputFile] and returns it.
  ///
  /// Throws `OutputSameAsInputFailure` when [outputFile] is [inputFile], and
  /// `CancelledFailure` when [context] is cancelled.
  Future<File> extract({
    required File inputFile,
    required PageSelection selection,
    required File outputFile,
    TaskContext? context,
  });
}
