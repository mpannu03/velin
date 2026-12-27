import 'dart:ui' as ui;

import 'package:velin/core/error/app_failure.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/core/result/result.dart';

/// Page previews without pdfium: files open at once, with as many pages as
/// [pageCounts] says, each drawn as a sheet with a few lines of "text".
/// A path that is not listed cannot be previewed.
class FakePagePreviews implements PagePreviewRenderer {
  FakePagePreviews(this.pageCounts);

  final Map<String, int> pageCounts;

  @override
  Future<Result<PagePreviewDocument>> openPreview(String path) {
    final pageCount = pageCounts[path];
    return Future.value(
      pageCount == null
          ? Failure(FileNotFoundFailure(path: path))
          : Success(_FakePages(pageCount)),
    );
  }
}

class _FakePages implements PagePreviewDocument {
  _FakePages(this.pageCount);

  @override
  final int pageCount;

  @override
  double aspectRatio(int page) => 0.75;

  @override
  Future<ui.Image?> renderPage(int page, {required int width}) async {
    final height = (width / 0.75).round();
    final unit = width / 12;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src);

    for (var line = 0; line < 9; line++) {
      final isTitle = line == 0;
      final length = isTitle ? 5 : 8 - (line * page) % 4;
      canvas.drawRect(
        ui.Rect.fromLTWH(
          2 * unit,
          (2 + line * 1.4) * unit,
          length * unit,
          isTitle ? unit * 0.7 : unit * 0.4,
        ),
        ui.Paint()..color = ui.Color(isTitle ? 0xFF8A90A8 : 0xFFC8CCD8),
      );
    }

    return recorder.endRecording().toImageSync(width, height);
  }

  @override
  Future<void> dispose() async {}
}
