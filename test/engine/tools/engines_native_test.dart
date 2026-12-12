@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:velin/core/error/error.dart';
import 'package:velin/engine/engine.dart';

import '../../helpers/native_pdf.dart';

/// Checks of the tool engines still in `lib/engine/tools` against the real
/// pdfium binary. Each moves next to its implementation as its tool moves
/// into its feature (#43). Run only these with `flutter test --tags pdfium`.
void main() {
  late Directory dir;

  setUpAll(initializePdfium);

  setUp(() => dir = Directory.systemTemp.createTempSync('velin_engines_'));

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  test('image to PDF rejects an unreadable image', () async {
    final notAnImage = file('fake.png')..writeAsStringSync('not an image');

    await expectLater(
      const ImageToPdfEngine().convert(
        input: ImageToPdfInput(images: [notAnImage]),
        outputFile: file('out.pdf'),
      ),
      throwsA(isA<InvalidImageFailure>()),
    );
    expect(file('out.pdf').existsSync(), isFalse);
  });
}
