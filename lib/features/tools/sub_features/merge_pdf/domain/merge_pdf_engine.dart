import 'dart:io';

import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/domain/merge_pdf_input.dart';

/// Merges PDFs, in order, into one file.
abstract interface class MergePdfEngine {
  /// Writes the pages of [inputs] to [outputFile] and returns it.
  ///
  /// Throws `OutputSameAsInputFailure` when [outputFile] is one of the
  /// inputs, and `CancelledFailure` when [context] is cancelled.
  Future<File> merge({
    required List<MergePdfInput> inputs,
    required File outputFile,
    TaskContext? context,
  });
}
