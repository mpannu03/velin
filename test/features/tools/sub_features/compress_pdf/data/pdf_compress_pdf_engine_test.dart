@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:velin/core/error/error.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/compress_pdf/data/pdf_compress_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/compress_pdf/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfCompressPdfEngine] on a real PDF (made with pdfium). Run only the
/// native tests with `flutter test --tags pdfium`.
void main() {
  const engine = PdfCompressPdfEngine();
  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_compress_');
    samplePdf = await createSamplePdf(dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  test('writes an output no larger than the input', () async {
    final output = await engine.compress(
      input: CompressPdfInput(file: samplePdf),
      outputFile: file('compressed.pdf'),
    );

    expect(output.lengthSync(), greaterThan(0));
    expect(output.lengthSync(), lessThanOrEqualTo(samplePdf.lengthSync()));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('refuses to overwrite its input', () async {
    final original = samplePdf.readAsBytesSync();

    await expectLater(
      engine.compress(
        input: CompressPdfInput(file: samplePdf),
        outputFile: samplePdf,
      ),
      throwsA(isA<OutputSameAsInputFailure>()),
    );
    expect(samplePdf.readAsBytesSync(), original);
  });

  test('a pre-cancelled task writes nothing', () async {
    await expectLater(
      engine.compress(
        input: CompressPdfInput(file: samplePdf),
        outputFile: file('compressed.pdf'),
        context: TaskContext.detached()..token.cancel(),
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(file('compressed.pdf').existsSync(), isFalse);
  });
}
