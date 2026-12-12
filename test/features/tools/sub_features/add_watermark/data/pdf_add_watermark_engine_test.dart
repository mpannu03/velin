@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_manipulator/pdf_manipulator.dart' show Pdf;
import 'package:velin/core/error/error.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/add_watermark/data/pdf_add_watermark_engine.dart';
import 'package:velin/features/tools/sub_features/add_watermark/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfAddWatermarkEngine] against the real pdf_manipulator binary. Run only
/// the native tests with `flutter test --tags pdfium`.
void main() {
  final engine = PdfAddWatermarkEngine(pdf: Pdf());
  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_watermark_');
    samplePdf = await createSamplePdf(dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  test('writes a text watermark', () async {
    final output = await engine.addWatermark(
      input: AddWatermarkInput(file: samplePdf, outputFile: file('out.pdf')),
    );

    expect(output.lengthSync(), greaterThan(samplePdf.lengthSync()));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('rejects an unreadable watermark image', () async {
    final notAnImage = file('fake.png')..writeAsStringSync('not an image');

    await expectLater(
      engine.addWatermark(
        input: AddWatermarkInput(
          file: samplePdf,
          outputFile: file('out.pdf'),
          type: WatermarkType.image,
          imageFile: notAnImage,
        ),
      ),
      throwsA(isA<InvalidImageFailure>()),
    );
    expect(file('out.pdf').existsSync(), isFalse);
  });

  test('refuses to overwrite its input', () async {
    final original = samplePdf.readAsBytesSync();

    await expectLater(
      engine.addWatermark(
        input: AddWatermarkInput(file: samplePdf, outputFile: samplePdf),
      ),
      throwsA(isA<OutputSameAsInputFailure>()),
    );
    expect(samplePdf.readAsBytesSync(), original);
  });

  test('a pre-cancelled task writes nothing', () async {
    await expectLater(
      engine.addWatermark(
        input: AddWatermarkInput(file: samplePdf, outputFile: file('out.pdf')),
        context: TaskContext.detached()..token.cancel(),
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(file('out.pdf').existsSync(), isFalse);
  });
}
