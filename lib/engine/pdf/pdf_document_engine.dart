import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/document/engine/engine.dart';

import 'pdf.dart';

class PdfDocumentEngine implements DocumentEngine {
  PdfDocumentEngine({required this.document, PdfViewerController? controller})
    : _controller = controller ?? PdfViewerController() {
    _actions = PdfDocumentEngineActions(_controller);
    _controller.addListener(_onControllerChanged);
  }

  @override
  final Document document;

  final PdfViewerController _controller;

  late final PdfDocumentEngineActions _actions;

  PdfTextSearchCapability? _textSearch;

  PdfBookmarkCapability? _bookmark;

  PdfAnnotationCapability? _annotation;

  DocumentEngineListener? _listener;

  double? _lastZoom;

  /// Keep annotations boiler as pdfrx implementation is not fully
  /// implemented comments is marked false.
  @override
  DocumentEngineCapabilities get capabilities =>
      const DocumentEngineCapabilities(
        textSelection: true,
        search: true,
        bookmarks: true,
        comments: false,
      );

  @override
  DocumentEngineSnapshot get snapshot {
    return DocumentEngineSnapshot(
      currentPage: _controller.pageNumber,
      pageCount: _controller.pageCount,
      zoom: _controller.currentZoom,
    );
  }

  @override
  TextSearchCapability? get textSearch => _textSearch;

  @override
  BookmarkCapability? get bookmark => _bookmark;

  @override
  AnnotationCapability? get annotation => _annotation;

  @override
  DocumentEngineActions get actions => _actions;

  @override
  DocumentEngineListener? get listener => _listener;

  @override
  set listener(DocumentEngineListener? listener) {
    _listener = listener;
  }

  @override
  Widget buildViewer({required DocumentEngineConfig config}) {
    return PdfViewer.file(
      document.path,
      controller: _controller,
      passwordProvider: config.passwordProvider,
      initialPageNumber: config.initialPageNumber ?? 1,
      params: PdfViewerParams(
        backgroundColor: config.backgroundColor ?? Colors.grey,
        onPageChanged: _onPageChanged,
        onViewerReady: (_, _) => _onViewerReady(),
        sizeDelegateProvider: PdfViewerSizeDelegateProviderLegacy(
          calculateInitialZoom: (document, _, _, coverZoom) {
            return config.initialZoom ??
                initialZoom(
                  pageWidth: document.pages.first.width,
                  coverZoom: coverZoom,
                );
          },
        ),
        viewerOverlayBuilder: (context, _, _) => [
          PdfViewerScrollThumb(
            controller: _controller,
            thumbSize: const Size(_thumbThickness, _thumbLength),
            thumbBuilder: _buildScrollThumb,
          ),
          PdfViewerScrollThumb(
            controller: _controller,
            orientation: ScrollbarOrientation.bottom,
            thumbSize: const Size(_thumbLength, _thumbThickness),
            thumbBuilder: _buildScrollThumb,
          ),
        ],
        pagePaintCallbacks: [
          (canvas, pageRect, page) {
            _textSearch?.pageTextMatchPaintCallback(canvas, pageRect, page);
          },
        ],
        textSelectionParams: PdfTextSelectionParams(
          onTextSelectionChange: (selection) async {
            final text = await selection.getSelectedText();
            _listener?.onTextSelected(text);
          },
        ),
      ),
    );
  }

  /// Widest a page opens at, in logical pixels, so large windows don't blow
  /// pages up to an uncomfortable reading size.
  static const double _maxInitialPageWidth = 1000;

  static const double _thumbThickness = 12;

  static const double _thumbLength = 56;

  /// Fit-to-width (pdfrx's cover zoom for a vertical page stack), capped at
  /// [_maxInitialPageWidth].
  @visibleForTesting
  static double initialZoom({
    required double pageWidth,
    required double coverZoom,
  }) {
    if (pageWidth <= 0) return coverZoom;
    final capZoom = _maxInitialPageWidth / pageWidth;
    return math.min(coverZoom, capZoom);
  }

  Widget _buildScrollThumb(
    BuildContext context,
    Size thumbSize,
    int? pageNumber,
    PdfViewerController controller,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(thumbSize.shortestSide),
          ),
        ),
      ),
    );
  }

  void _onControllerChanged() {
    final zoom = _controller.currentZoom;

    if (_lastZoom == zoom) {
      return;
    }

    _lastZoom = zoom;
    _listener?.onZoomChanged(zoom);
  }

  void _onPageChanged(int? pageNumber) {
    _listener?.onPageChanged(pageNumber);
  }

  void _onViewerReady() {
    _textSearch ??= PdfTextSearchCapability(PdfTextSearcher(_controller));

    _bookmark ??= PdfBookmarkCapability(_controller);

    _annotation ??= PdfAnnotationCapability(_controller);

    _lastZoom = _controller.currentZoom;

    _listener?.onReady();
    _listener?.onPageChanged(_controller.pageNumber);
    _listener?.onZoomChanged(_controller.currentZoom);
  }
}
