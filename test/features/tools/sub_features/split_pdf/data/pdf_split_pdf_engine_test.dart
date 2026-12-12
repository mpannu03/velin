@Tags(['pdfium'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:velin/core/error/error.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/core/task/task.dart';
import 'package:velin/features/tools/sub_features/split_pdf/data/pdf_split_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/split_pdf/domain/domain.dart';

import '../../../../../helpers/native_pdf.dart';

/// [PdfSplitPdfEngine] against the real pdfium binary. Run only the native
/// tests with `flutter test --tags pdfium`.
void main() {
  const engine = PdfSplitPdfEngine();
  late Directory dir;
  late File samplePdf;
  late Directory outputDirectory;

  setUpAll(initializePdfium);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('velin_split_');
    samplePdf = await createSamplePdf(dir);
    outputDirectory = Directory(p.join(dir.path, 'split'));
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('writes one file per page group', () async {
    final byCount = await engine.split(
      input: SplitPdfInput(
        file: samplePdf,
        mode: SplitPdfMode.byPageCount,
        pageCount: 2,
      ),
      outputDirectory: outputDirectory,
    );
    final bySelection = await engine.split(
      input: SplitPdfInput(
        file: samplePdf,
        mode: SplitPdfMode.bySelection,
        selections: [
          const PageSelectionParser().parse('1'),
          const PageSelectionParser().parse('2-3'),
        ],
      ),
      outputDirectory: Directory(p.join(dir.path, 'selection')),
    );

    expect(byCount, hasLength(2));
    expect(bySelection, hasLength(2));
    expect(
      dir.listSync(recursive: true).where((e) => e.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('declining to overwrite leaves existing files untouched', () async {
    final first = await engine.split(
      input: SplitPdfInput(file: samplePdf, mode: SplitPdfMode.extractAllPages),
      outputDirectory: outputDirectory,
    );
    final before = first.first.readAsBytesSync();

    await expectLater(
      engine.split(
        input: SplitPdfInput(
          file: samplePdf,
          mode: SplitPdfMode.extractAllPages,
        ),
        outputDirectory: outputDirectory,
        confirmOverwrite: (_) async => false,
      ),
      throwsA(isA<CancelledFailure>()),
    );
    expect(first.first.readAsBytesSync(), before);
  });

  test('cancelling midway removes the files already written', () async {
    final token = CancellationToken();
    final context = TaskContext(
      token: token,
      // Cancel as soon as the first file has been written.
      onProgress: (fraction) {
        if (fraction > 0) token.cancel();
      },
    );

    await expectLater(
      engine.split(
        input: SplitPdfInput(
          file: samplePdf,
          mode: SplitPdfMode.extractAllPages,
        ),
        outputDirectory: outputDirectory,
        context: context,
      ),
      throwsA(isA<CancelledFailure>()),
    );

    expect(outputDirectory.listSync(), isEmpty);
  });
}
