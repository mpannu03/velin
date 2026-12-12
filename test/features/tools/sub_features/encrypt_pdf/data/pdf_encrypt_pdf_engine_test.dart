@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_manipulator/pdf_manipulator.dart' show Pdf;
import 'package:velin/core/error/error.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/encrypt_pdf/data/pdf_encrypt_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/encrypt_pdf/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfEncryptPdfEngine] against the real pdf_manipulator binary. Run only
/// the native tests with `flutter test --tags pdfium`. The round trip with
/// decryption is in the decrypt_pdf engine test.
void main() {
  final engine = PdfEncryptPdfEngine(pdf: Pdf());
  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_encrypt_');
    samplePdf = await createSamplePdf(dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  test('writes an encrypted copy', () async {
    final output = await engine.encrypt(
      EncryptPdfInput(
        inputFile: samplePdf,
        outputFile: file('locked.pdf'),
        ownerPassword: 'owner',
      ),
    );

    expect(output.lengthSync(), greaterThan(0));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('refuses to overwrite its input', () async {
    final original = samplePdf.readAsBytesSync();

    await expectLater(
      engine.encrypt(
        EncryptPdfInput(
          inputFile: samplePdf,
          outputFile: samplePdf,
          ownerPassword: 'owner',
        ),
      ),
      throwsA(isA<OutputSameAsInputFailure>()),
    );
    expect(samplePdf.readAsBytesSync(), original);
  });

  test('a pre-cancelled task writes nothing', () async {
    await expectLater(
      engine.encrypt(
        EncryptPdfInput(
          inputFile: samplePdf,
          outputFile: file('locked.pdf'),
          ownerPassword: 'owner',
        ),
        context: TaskContext.detached()..token.cancel(),
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(file('locked.pdf').existsSync(), isFalse);
  });
}
