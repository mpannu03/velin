@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_manipulator/io.dart' show PdfFile;
import 'package:pdf_manipulator/pdf_manipulator.dart' show Pdf;
import 'package:velin/core/error/error.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/data/pdf_decrypt_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/encrypt_pdf/data/pdf_encrypt_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/encrypt_pdf/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfDecryptPdfEngine] against the real pdf_manipulator binary. Run only
/// the native tests with `flutter test --tags pdfium`.
void main() {
  final pdf = Pdf();
  final engine = PdfDecryptPdfEngine(pdf: pdf);
  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_decrypt_');
    samplePdf = await createSamplePdf(dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  test('decrypts what the encrypt engine wrote, given the password', () async {
    await PdfEncryptPdfEngine(pdf: pdf).encrypt(
      EncryptPdfInput(
        inputFile: samplePdf,
        outputFile: file('locked.pdf'),
        ownerPassword: 'owner',
        userPassword: 'user',
      ),
    );

    await expectLater(
      engine.decrypt(
        DecryptPdfInput(
          inputFile: file('locked.pdf'),
          outputFile: file('wrong.pdf'),
          password: 'nope',
        ),
      ),
      throwsA(anything),
    );
    expect(file('wrong.pdf').existsSync(), isFalse);

    await engine.decrypt(
      DecryptPdfInput(
        inputFile: file('locked.pdf'),
        outputFile: file('unlocked.pdf'),
        password: 'user',
      ),
    );

    expect(file('unlocked.pdf').lengthSync(), greaterThan(0));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('decrypts a document that only restricts permissions', () async {
    await PdfEncryptPdfEngine(pdf: pdf).encrypt(
      EncryptPdfInput(
        inputFile: samplePdf,
        outputFile: file('restricted.pdf'),
        ownerPassword: 'owner',
        permissions: const PdfPermissions.none(),
      ),
    );

    // Opens without a password, and reports what is not allowed.
    final before = await pdf.info(PdfFile(file('restricted.pdf')));
    expect(before.encryption?.requiresPassword, isFalse);
    expect(before.encryption?.permissions.canCopy, isFalse);
    expect(before.encryption?.permissions.canPrint, isFalse);

    await engine.decrypt(
      DecryptPdfInput(
        inputFile: file('restricted.pdf'),
        outputFile: file('open.pdf'),
      ),
    );

    final after = await pdf.info(PdfFile(file('open.pdf')));
    expect(after.encryption, isNull);
    expect(after.pageCount, 3);
  });

  test('reports a document that is not encrypted', () async {
    await expectLater(
      engine.decrypt(
        DecryptPdfInput(inputFile: samplePdf, outputFile: file('out.pdf')),
      ),
      throwsA(isA<DocumentNotEncryptedFailure>()),
    );
    expect(file('out.pdf').existsSync(), isFalse);
  });

  test('refuses to overwrite its input', () async {
    final original = samplePdf.readAsBytesSync();

    await expectLater(
      engine.decrypt(
        DecryptPdfInput(inputFile: samplePdf, outputFile: samplePdf),
      ),
      throwsA(isA<OutputSameAsInputFailure>()),
    );
    expect(samplePdf.readAsBytesSync(), original);
  });
}
