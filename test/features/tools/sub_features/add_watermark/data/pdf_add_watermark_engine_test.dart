@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdf_manipulator/pdf_manipulator.dart' show Pdf;
import 'package:pdfrx_engine/pdfrx_engine.dart' show PdfDocument;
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

  /// The mean colour of the pixels on page 1 that are not background.
  Future<(int, int, int)> inkColor(File pdf) async {
    final document = await PdfDocument.openFile(pdf.path);
    try {
      final image = (await document.pages.first.render(
        backgroundColor: 0xffffffff,
      ))!;
      final pixels = image.pixels; // BGRA
      var (r, g, b, count) = (0, 0, 0, 0);
      for (var i = 0; i < pixels.length; i += 4) {
        if (pixels[i] + pixels[i + 1] + pixels[i + 2] > 600) continue;
        b += pixels[i];
        g += pixels[i + 1];
        r += pixels[i + 2];
        count++;
      }
      image.dispose();
      expect(count, greaterThan(0), reason: 'nothing was drawn');
      return (r ~/ count, g ~/ count, b ~/ count);
    } finally {
      await document.dispose();
    }
  }

  test('draws the text in the chosen colour', () async {
    final output = await engine.addWatermark(
      input: AddWatermarkInput(
        file: samplePdf,
        outputFile: file('out.pdf'),
        colorHex: '#204080',
        opacity: 1,
        xOffset: 5,
      ),
    );

    final (r, g, b) = await inkColor(output);
    expect(r, closeTo(0x20, 40));
    expect(g, closeTo(0x40, 40));
    expect(b, closeTo(0x80, 40));
  });

  test('stamps an image', () async {
    final green = img.Image(width: 40, height: 20)
      ..clear(img.ColorRgb8(0, 160, 0));
    final png = file('stamp.png')..writeAsBytesSync(img.encodePng(green));

    final output = await engine.addWatermark(
      input: AddWatermarkInput(
        file: samplePdf,
        outputFile: file('out.pdf'),
        type: WatermarkType.image,
        imageFile: png,
        opacity: 1,
        rotation: 0,
      ),
    );

    final (r, g, b) = await inkColor(output);
    expect(g, greaterThan(r + 80));
    expect(g, greaterThan(b + 80));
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
