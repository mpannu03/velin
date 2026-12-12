@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx_engine/pdfrx_engine.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/data/pdf_merge_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfMergePdfEngine] against the real pdfium binary. Run only the native
/// tests with `flutter test --tags pdfium`.
void main() {
  const engine = PdfMergePdfEngine();
  late Directory dir;
  late File samplePdf;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_merge_');
    samplePdf = await createSamplePdf(dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  File file(String name) => File(p.join(dir.path, name));

  Future<int> pageCount(File pdf) async {
    final document = await PdfDocument.openFile(pdf.path);
    try {
      return document.pages.length;
    } finally {
      await document.dispose();
    }
  }

  test('merges the selected pages of each input, in order', () async {
    final output = await engine.merge(
      inputs: [
        MergePdfInput(file: samplePdf),
        MergePdfInput(
          file: samplePdf,
          selection: const PageSelectionParser().parse('2'),
        ),
      ],
      outputFile: file('merged.pdf'),
    );

    expect(output.path, file('merged.pdf').path);
    expect(await pageCount(output), 4);
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('refuses to overwrite one of its inputs', () async {
    final original = samplePdf.readAsBytesSync();

    await expectLater(
      engine.merge(
        inputs: [MergePdfInput(file: samplePdf)],
        outputFile: samplePdf,
      ),
      throwsA(isA<OutputSameAsInputFailure>()),
    );
    expect(samplePdf.readAsBytesSync(), original);
  });

  test('a pre-cancelled task writes nothing', () async {
    final context = TaskContext.detached()..token.cancel();

    await expectLater(
      engine.merge(
        inputs: [MergePdfInput(file: samplePdf)],
        outputFile: file('merged.pdf'),
        context: context,
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(file('merged.pdf').existsSync(), isFalse);
  });
}
