import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/shared/theme/theme.dart';

/// The picture of one page, [width] wide; blank paper until it is rendered.
class PageThumbnail extends StatefulWidget {
  const PageThumbnail({
    required this.document,
    required this.page,
    required this.width,
    super.key,
  });

  final PagePreviewDocument document;

  /// 1-based.
  final int page;
  final double width;

  @override
  State<PageThumbnail> createState() => _PageThumbnailState();
}

class _PageThumbnailState extends State<PageThumbnail> {
  ui.Image? _image;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;

    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final width = (widget.width * pixelRatio).ceil();
    unawaited(
      widget.document.renderPage(widget.page, width: width).then((image) {
        if (!mounted) {
          image?.dispose();
          return;
        }
        setState(() => _image = image);
      }, onError: (Object _) {}),
    );
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final image = _image;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.page),
      child: SizedBox(
        width: widget.width,
        height: widget.width / widget.document.aspectRatio(widget.page),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadius.page),
          ),
          child: image == null
              ? ColoredBox(color: colors.surfaceContainerLow)
              : RawImage(image: image, fit: BoxFit.fill),
        ),
      ),
    );
  }
}
