@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx_engine/pdfrx_engine.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/data/pdf_rotate_pdf_engine.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfRotatePdfEngine] against the real pdfium binary. Run only the native
/// tests with `flutter test --tags pdfium`.
void main() {
  const engine = PdfRotatePdfEngine();
  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_rotate_');
    samplePdf = await createSamplePdf(dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  Future<List<PdfPageRotation>> rotations(File pdf) async {
    final document = await PdfDocument.openFile(pdf.path);
    try {
      return [for (final page in document.pages) page.rotation];
    } finally {
      await document.dispose();
    }
  }

  test('rotates only the selected pages', () async {
    final output = await engine.rotate(
      inputFile: samplePdf,
      outputFile: file('rotated.pdf'),
      degrees: 90,
      selection: const PageSelectionParser().parse('2'),
    );

    expect(await rotations(output), [
      PdfPageRotation.none,
      PdfPageRotation.clockwise90,
      PdfPageRotation.none,
    ]);
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('rejects an angle other than 90, 180 or 270', () async {
    await expectLater(
      engine.rotate(
        inputFile: samplePdf,
        outputFile: file('rotated.pdf'),
        degrees: 45,
      ),
      throwsArgumentError,
    );
  });

  test('rejects page numbers beyond the document', () async {
    await expectLater(
      engine.rotate(
        inputFile: samplePdf,
        outputFile: file('rotated.pdf'),
        degrees: 90,
        selection: const PageSelectionParser().parse('9'),
      ),
      // Engines may throw the raw selection error; the task boundary maps it.
      throwsA(
        predicate<Object>(
          (error) => mapError(error, null) is InvalidPageSelectionFailure,
        ),
      ),
    );
  });

  test('refuses to overwrite its input', () async {
    final original = samplePdf.readAsBytesSync();

    await expectLater(
      engine.rotate(inputFile: samplePdf, outputFile: samplePdf, degrees: 90),
      throwsA(isA<OutputSameAsInputFailure>()),
    );
    expect(samplePdf.readAsBytesSync(), original);
  });

  test('a pre-cancelled task writes nothing', () async {
    await expectLater(
      engine.rotate(
        inputFile: samplePdf,
        outputFile: file('rotated.pdf'),
        degrees: 90,
        context: TaskContext.detached()..token.cancel(),
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(file('rotated.pdf').existsSync(), isFalse);
  });
}
