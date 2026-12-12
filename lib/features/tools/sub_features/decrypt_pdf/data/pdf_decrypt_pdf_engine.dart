import 'dart:io';

import 'package:pdf_manipulator/io.dart';
import 'package:pdf_manipulator/pdf_manipulator.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/file/safe_file_writer.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/domain/domain.dart';

/// [DecryptPdfEngine] on pdf_manipulator.
final class PdfDecryptPdfEngine implements DecryptPdfEngine {
  const PdfDecryptPdfEngine({required this._pdf});

  final Pdf _pdf;

  @override
  Future<File> decrypt(DecryptPdfInput input, {TaskContext? context}) async {
    context?.throwIfCancelled();

    if (!input.inputFile.existsSync()) {
      throw FileSystemException('Input file not found.', input.inputFile.path);
    }

    // FileSink.create truncates its target immediately, so writing over the
    // input would destroy it before it is read.
    ensureOutputDiffersFromInputs(input.outputFile, [input.inputFile]);

    return await writeAtomically(input.outputFile, (temporary) async {
      final source = FileSource(input.inputFile);
      final output = await FileSink.create(temporary);

      try {
        await _pdf.decrypt(source, output, password: input.password);

        // Throwing here discards the temporary file, so nothing is saved.
        context?.throwIfCancelled();
        // pdf_manipulator raises a StateError when the document has no
        // /Encrypt entry: a wrong pick, not a crash.
        // ignore: avoid_catching_errors
      } on StateError catch (error, stackTrace) {
        throw DocumentNotEncryptedFailure(cause: error, stackTrace: stackTrace);
      } finally {
        await output.close();
      }
    });
  }
}
