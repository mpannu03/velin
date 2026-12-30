import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/core/error/map_error.dart';

import 'package:velin/core/settings/settings.dart';
import 'package:velin/engine/pdf/pdf.dart';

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
        onDocumentLoadFinished: _onLoadFinished,
        // The listener shows the failure; pdfrx's own banner is a stack trace.
        errorBannerBuilder: (_, _, _, _) => const SizedBox.shrink(),
        sizeDelegateProvider: PdfViewerSizeDelegateProviderLegacy(
          calculateInitialZoom: (document, _, fitZoom, coverZoom) {
            return initialZoom(
              config.openingZoom,
              pageWidth: document.pages.first.width,
              fitZoom: fitZoom,
              coverZoom: coverZoom,
            );
          },
        ),
        viewerOverlayBuilder: (context, _, _) => [
          PdfViewerScrollThumb(
            controller: _controller,
            thumbSize: const Size(_thumbThickness, _thumbLength),
            thumbBuilder: (_, size, _, _) => PdfScrollThumb(size: size),
          ),
          PdfViewerScrollThumb(
            controller: _controller,
            orientation: ScrollbarOrientation.bottom,
            thumbSize: const Size(_thumbLength, _thumbThickness),
            thumbBuilder: (_, size, _, _) => PdfScrollThumb(size: size),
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

  /// Widest a page opens at with [OpeningZoom.comfortable], in logical
  /// pixels, so large windows don't blow pages up to an uncomfortable
  /// reading size.
  static const double _maxInitialPageWidth = 1000;

  static const double _thumbThickness = 12;

  static const double _thumbLength = 56;

  /// The zoom a document opens at.
  ///
  /// [fitZoom] shows the whole page the document opens at. [coverZoom] fits
  /// the width of a vertical page stack; [OpeningZoom.comfortable] caps it
  /// at [_maxInitialPageWidth].
  @visibleForTesting
  static double initialZoom(
    OpeningZoom openingZoom, {
    required double pageWidth,
    required double fitZoom,
    required double coverZoom,
  }) {
    return switch (openingZoom) {
      OpeningZoom.comfortable when pageWidth > 0 => math.min(
        coverZoom,
        _maxInitialPageWidth / pageWidth,
      ),
      OpeningZoom.comfortable || OpeningZoom.fitWidth => coverZoom,
      OpeningZoom.wholePage => fitZoom,
    };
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

  void _onLoadFinished(PdfDocumentRef documentRef, bool succeeded) {
    if (succeeded) return;

    final PdfDocumentListenable(:error, :stackTrace) = documentRef
        .resolveListenable();
    _listener?.onOpenFailed(
      mapError(error ?? StateError('The PDF did not load'), stackTrace),
    );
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
