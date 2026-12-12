import 'dart:io';

import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/domain/decrypt_pdf_input.dart';

/// Removes the password protection from a PDF.
abstract interface class DecryptPdfEngine {
  /// Writes a decrypted copy of `input.inputFile` to `input.outputFile`
  /// and returns it.
  ///
  /// Throws `DocumentNotEncryptedFailure` when the input has no encryption,
  /// `OutputSameAsInputFailure` when the two are the same file, and
  /// `CancelledFailure` when [context] is cancelled.
  Future<File> decrypt(DecryptPdfInput input, {TaskContext? context});
}
