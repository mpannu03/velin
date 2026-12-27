import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/features/tools/widgets/file_selection/page_preview_scope.dart';

/// Opens the PDF at [filePath] for previews with the renderer of the
/// [PagePreviewScope] above, and closes it again.
class PagePreviewBuilder extends StatefulWidget {
  const PagePreviewBuilder({
    required this.filePath,
    required this.builder,
    this.onOpened,
    super.key,
  });

  final String filePath;

  /// Called with the open document; `null` while opening, or for good when
  /// `failed`.
  final Widget Function(
    BuildContext context,
    PagePreviewDocument? document, {
    required bool failed,
  })
  builder;

  final ValueChanged<PagePreviewDocument>? onOpened;

  @override
  State<PagePreviewBuilder> createState() => _PagePreviewBuilderState();
}

class _PagePreviewBuilderState extends State<PagePreviewBuilder> {
  PagePreviewDocument? _document;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  @override
  void didUpdateWidget(PagePreviewBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _close();
      _failed = false;
      unawaited(_open());
    }
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  Future<void> _open() async {
    final path = widget.filePath;

    final renderer = PagePreviewScope.maybeRead(context);
    if (renderer == null) {
      _failed = true;
      return;
    }

    final result = await renderer.openPreview(path);
    if (!mounted || path != widget.filePath) {
      if (result case Success(:final data)) await data.dispose();
      return;
    }

    setState(() {
      switch (result) {
        case Success(:final data):
          _document = data;
        case Failure():
          _failed = true;
      }
    });
    if (_document case final document?) widget.onOpened?.call(document);
  }

  void _close() {
    unawaited(_document?.dispose());
    _document = null;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _document, failed: _failed);
}
