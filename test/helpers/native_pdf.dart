import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfrx_engine/pdfrx_engine.dart' show pdfrxInitialize;
import 'package:velin/engine/engine.dart';

/// Helpers for tests tagged `pdfium`, which load the real native libraries.

/// Loads pdfium. Call once per file, from `setUpAll`.
Future<void> initializePdfium() {
  return pdfrxInitialize(
    tmpPath: Directory.systemTemp.createTempSync('velin_pdfium_').path,
  );
}

/// Writes `sample.pdf` into [dir]: [pages] blank 300×200 pages.
Future<File> createSamplePdf(Directory dir, {int pages = 3}) async {
  final png = File(p.join(dir.path, 'page.png'))
    ..writeAsBytesSync(
      img.encodePng(img.Image(width: 300, height: 200, numChannels: 4)),
    );

  final pdf = File(p.join(dir.path, 'sample.pdf'));

  await const ImageToPdfEngine().convert(
    input: ImageToPdfInput(images: List.filled(pages, png)),
    outputFile: pdf,
  );

  return pdf;
}
