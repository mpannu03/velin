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

    // FileSink.open truncates its target immediately, so writing over the
    // input would destroy it before it is read.
    ensureOutputDiffersFromInputs(input.outputFile, [input.inputFile]);

    // pdf_manipulator decrypts a document that has no /Encrypt entry
    // without complaint, so check first and write nothing.
    if (!await _isEncrypted(input)) throw const DocumentNotEncryptedFailure();
    context?.throwIfCancelled();

    return await writeAtomically(input.outputFile, (temporary) async {
      final output = await FileSink.open(temporary);

      try {
        await _pdf.resave(
          PdfFile(input.inputFile, password: input.password),
          output,
          save: const PdfSave.full(encryption: PdfEncryption.remove()),
        );

        // Throwing here discards the temporary file, so nothing is saved.
        context?.throwIfCancelled();
      } finally {
        await output.close();
      }
    });
  }

  Future<bool> _isEncrypted(DecryptPdfInput input) async {
    final info = await _pdf.info(
      PdfFile(input.inputFile, password: input.password),
    );
    return info.encryption != null;
  }
}
