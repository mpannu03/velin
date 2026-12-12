@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:velin/core/error/error.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/data/pdf_pdf_to_image_engine.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfPdfToImageEngine] against the real pdfium binary: background-isolate
/// encoding interleaved with pdfium, and atomic writes. Run only the native
/// tests with `flutter test --tags pdfium`.
void main() {
  const engine = PdfPdfToImageEngine();
  late Directory dir;
  late File samplePdf;
  late Directory outputDirectory;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_pdf_to_image_');
    samplePdf = await createSamplePdf(dir);
    outputDirectory = Directory(p.join(dir.path, 'images'));
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('writes one image per page', () async {
    final images = await engine.convert(
      input: PdfToImageInput(file: samplePdf),
      outputDirectory: outputDirectory,
    );

    expect(images, hasLength(3));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('writes only the selected pages', () async {
    final images = await engine.convert(
      input: PdfToImageInput(
        file: samplePdf,
        selection: const PageSelectionParser().parse('2'),
        dpi: 72,
      ),
      outputDirectory: outputDirectory,
    );

    expect(images, hasLength(1));
  });

  test('encodes valid images off the UI isolate', () async {
    final images = await engine.convert(
      input: PdfToImageInput(
        file: samplePdf,
        colorMode: PdfImageColorMode.grayscale,
        format: PdfImageFormat.jpeg,
      ),
      outputDirectory: outputDirectory,
    );

    expect(img.decodeJpg(images.first.readAsBytesSync()), isNotNull);
  });

  test('rejects an unsupported resolution', () async {
    await expectLater(
      engine.convert(
        input: PdfToImageInput(file: samplePdf, dpi: 100),
        outputDirectory: outputDirectory,
      ),
      throwsArgumentError,
    );
  });

  test('reports progress up to completion', () async {
    final progress = <double>[];

    await engine.convert(
      input: PdfToImageInput(file: samplePdf, dpi: 72),
      outputDirectory: outputDirectory,
      context: TaskContext(onProgress: progress.add),
    );

    expect(progress.first, 0);
    expect(progress.last, 1);
    expect(progress, orderedEquals([...progress]..sort()));
  });

  test('declining to overwrite leaves existing images untouched', () async {
    outputDirectory.createSync();
    final existing = File(p.join(outputDirectory.path, 'sample_page_1.png'))
      ..writeAsStringSync('keep me');

    await expectLater(
      engine.convert(
        input: PdfToImageInput(file: samplePdf, dpi: 72),
        outputDirectory: outputDirectory,
        confirmOverwrite: (_) async => false,
      ),
      throwsA(isA<CancelledFailure>()),
    );

    expect(existing.readAsStringSync(), 'keep me');
    expect(outputDirectory.listSync(), hasLength(1));
  });
}
