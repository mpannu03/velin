import 'dart:ui' as ui;

import 'package:velin/core/result/result.dart';

/// Opens documents for on-screen page previews.
///
/// Implemented in `engine/rendering`; features depend on this contract so
/// they never import an engine directly.
abstract interface class PagePreviewRenderer {
  /// Opens the document at [path]. The caller disposes the result.
  Future<Result<PagePreviewDocument>> openPreview(String path);
}

/// An open document that renders small page images for on-screen previews,
/// e.g. the page grid next to a tool form.
///
/// Call [dispose] when the preview goes away; renders still queued then
/// resolve to null.
abstract interface class PagePreviewDocument {
  int get pageCount;

  /// Width / height of [page] (1-based), as shown on screen.
  double aspectRatio(int page);

  /// Renders [page] (1-based) [width] pixels wide, or null if the preview
  /// was disposed first or the page could not be rendered.
  Future<ui.Image?> renderPage(int page, {required int width});

  Future<void> dispose();
}
