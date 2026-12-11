@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:velin/core/result/result.dart';
import 'package:velin/engine/engine.dart';

import '../../helpers/native_pdf.dart';

/// Thumbnail rendering against the real pdfium binary. Run with
/// `flutter test --tags pdfium`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_renderer_');
    samplePdf = await createSamplePdf(dir, pages: 2);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<Result<File>> render({int page = 1, String name = 'out.png'}) {
    return PdfPageRenderer().render(
      document: samplePdf,
      page: page,
      output: File(p.join(dir.path, name)),
      width: 150,
    );
  }

  test(
    'writes a PNG of the page at the asked width, keeping its shape',
    () async {
      final result = await render();

      final file = (result as Success<File>).data;
      final image = img.decodePng(file.readAsBytesSync())!;
      // The sample pages are 300×200.
      expect(image.width, 150);
      expect(image.height, 100);
    },
  );

  test('renders any page', () async {
    expect(await render(page: 2), isA<Success<File>>());
  });

  test('a page that does not exist is a Failure', () async {
    expect(await render(page: 3), isA<Failure<File>>());
  });

  test('a file that is not a PDF is a Failure', () async {
    samplePdf = File(p.join(dir.path, 'notes.pdf'))..writeAsStringSync('hi');

    expect(await render(), isA<Failure<File>>());
  });
}
