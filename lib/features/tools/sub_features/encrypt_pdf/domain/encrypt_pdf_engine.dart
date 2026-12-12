import 'dart:io';

import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/encrypt_pdf/domain/encrypt_pdf_input.dart';

/// Password-protects a PDF.
abstract interface class EncryptPdfEngine {
  /// Writes an encrypted copy of `input.inputFile` to `input.outputFile`
  /// and returns it.
  ///
  /// Throws `OutputSameAsInputFailure` when the two are the same file, and
  /// `CancelledFailure` when [context] is cancelled.
  Future<File> encrypt(EncryptPdfInput input, {TaskContext? context});
}
