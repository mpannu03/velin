@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx_engine/pdfrx_engine.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/extract_pdf/data/pdf_extract_pdf_engine.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfExtractPdfEngine] against the real pdfium binary. Run only the native
/// tests with `flutter test --tags pdfium`.
void main() {
  const engine = PdfExtractPdfEngine();
  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_extract_');
    samplePdf = await createSamplePdf(dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  PageSelection pages(String text) => const PageSelectionParser().parse(text);

  test('writes only the selected pages', () async {
    final output = await engine.extract(
      inputFile: samplePdf,
      selection: pages('1, 3'),
      outputFile: file('extracted.pdf'),
    );

    final document = await PdfDocument.openFile(output.path);
    addTearDown(document.dispose);
    expect(document.pages, hasLength(2));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('refuses to overwrite its input', () async {
    final original = samplePdf.readAsBytesSync();

    await expectLater(
      engine.extract(
        inputFile: samplePdf,
        selection: pages('1'),
        outputFile: samplePdf,
      ),
      throwsA(isA<OutputSameAsInputFailure>()),
    );
    expect(samplePdf.readAsBytesSync(), original);
  });

  test('a pre-cancelled task writes nothing', () async {
    await expectLater(
      engine.extract(
        inputFile: samplePdf,
        selection: pages('1'),
        outputFile: file('extracted.pdf'),
        context: TaskContext.detached()..token.cancel(),
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(file('extracted.pdf').existsSync(), isFalse);
  });
}
