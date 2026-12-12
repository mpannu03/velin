@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfrx_engine/pdfrx_engine.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/data/pdf_image_to_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfImageToPdfEngine] against the real pdfium binary. Run only the native
/// tests with `flutter test --tags pdfium`.
void main() {
  const engine = PdfImageToPdfEngine();
  late Directory dir;
  late File png;

  setUpAll(initializePdfium);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('velin_image_to_pdf_');
    png = File(p.join(dir.path, 'page.png'))
      ..writeAsBytesSync(
        img.encodePng(img.Image(width: 300, height: 200, numChannels: 4)),
      );
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  test('writes one page per image', () async {
    final output = await engine.convert(
      input: ImageToPdfInput(
        images: [png, png],
        pageSize: ImageToPdfPageSize.a4,
      ),
      outputFile: file('out.pdf'),
    );

    final document = await PdfDocument.openFile(output.path);
    addTearDown(document.dispose);
    expect(document.pages, hasLength(2));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('rejects an unreadable image', () async {
    final notAnImage = file('fake.png')..writeAsStringSync('not an image');

    await expectLater(
      engine.convert(
        input: ImageToPdfInput(images: [notAnImage]),
        outputFile: file('out.pdf'),
      ),
      throwsA(isA<InvalidImageFailure>()),
    );
    expect(file('out.pdf').existsSync(), isFalse);
  });

  test('a pre-cancelled task writes nothing', () async {
    await expectLater(
      engine.convert(
        input: ImageToPdfInput(images: [png]),
        outputFile: file('out.pdf'),
        context: TaskContext.detached()..token.cancel(),
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(file('out.pdf').existsSync(), isFalse);
  });
}
