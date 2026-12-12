import 'dart:io';

import 'package:velin/core/file/safe_file_writer.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/split_pdf/domain/split_pdf_input.dart';

/// Splits a PDF into several files.
abstract interface class SplitPdfEngine {
  /// Writes one PDF per page group of [input] into [outputDirectory] and
  /// returns them.
  ///
  /// When some outputs already exist, [confirmOverwrite] decides whether to
  /// replace them; declining throws `CancelledFailure`, as does cancelling
  /// [context]; cancelling midway removes the files already written.
  Future<List<File>> split({
    required SplitPdfInput input,
    required Directory outputDirectory,
    TaskContext? context,
    OverwriteConfirmation? confirmOverwrite,
  });
}
