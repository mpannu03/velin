import 'dart:io';

import 'package:pdf_manipulator/io.dart';
import 'package:pdf_manipulator/pdf_manipulator.dart' as manipulator;
import 'package:velin/core/file/safe_file_writer.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/encrypt_pdf/domain/domain.dart';

/// [EncryptPdfEngine] on pdf_manipulator.
final class PdfEncryptPdfEngine implements EncryptPdfEngine {
  const PdfEncryptPdfEngine({required this._pdf});

  final manipulator.Pdf _pdf;

  @override
  Future<File> encrypt(EncryptPdfInput input, {TaskContext? context}) async {
    context?.throwIfCancelled();

    if (!input.inputFile.existsSync()) {
      throw FileSystemException('Input file not found.', input.inputFile.path);
    }

    // FileSink.open truncates its target immediately, so writing over the
    // input would destroy it before it is read.
    ensureOutputDiffersFromInputs(input.outputFile, [input.inputFile]);

    return await writeAtomically(input.outputFile, (temporary) async {
      final output = await FileSink.open(temporary);

      try {
        await _pdf.resave(
          PdfFile(input.inputFile),
          output,
          save: manipulator.PdfSave.full(
            encryption: manipulator.PdfEncryption.password(
              ownerPassword: input.ownerPassword,
              // Null, not empty, for a document that opens without one.
              userPassword: input.userPassword.isEmpty
                  ? null
                  : input.userPassword,
              algorithm: _toAlgorithm(input.level),
              permissions: manipulator.PdfPermissions(
                canPrint: input.permissions.print,
                canPrintHighQuality: input.permissions.printHq,
                canModify: input.permissions.modify,
                canCopy: input.permissions.copy,
                canAnnotate: input.permissions.annotate,
                canFillForms: input.permissions.fillForms,
                canExtractForAccessibility: input.permissions.accessibility,
                canAssemble: input.permissions.assemble,
              ),
            ),
          ),
        );

        // Throwing here discards the temporary file, so nothing is saved.
        context?.throwIfCancelled();
      } finally {
        await output.close();
      }
    });
  }

  manipulator.PdfEncryptionAlgorithm _toAlgorithm(PdfEncryptionLevel level) {
    return switch (level) {
      PdfEncryptionLevel.aes256 => manipulator.PdfEncryptionAlgorithm.aesKey256,
      PdfEncryptionLevel.aes128 => manipulator.PdfEncryptionAlgorithm.aesKey128,
      PdfEncryptionLevel.rc4 => manipulator.PdfEncryptionAlgorithm.rc4Key128,
    };
  }
}
