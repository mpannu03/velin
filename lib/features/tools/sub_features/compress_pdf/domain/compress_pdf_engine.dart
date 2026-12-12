import 'dart:io';

import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/compress_pdf/domain/compress_pdf_input.dart';

/// Makes a PDF smaller by re-compressing its streams.
abstract interface class CompressPdfEngine {
  /// Writes a compressed copy of `input.file` to [outputFile] and returns
  /// it. The output is never larger than the input.
  ///
  /// Throws `PasswordRequiredFailure` for an encrypted input,
  /// `OutputSameAsInputFailure` when [outputFile] is the input, and
  /// `CancelledFailure` when [context] is cancelled.
  Future<File> compress({
    required CompressPdfInput input,
    required File outputFile,
    TaskContext? context,
  });
}
