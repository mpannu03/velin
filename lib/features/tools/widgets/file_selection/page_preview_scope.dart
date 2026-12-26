import 'package:material_ui/material_ui.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';

/// Hands the [PagePreviewRenderer] to the file pickers below it, so each tool
/// does not have to pass it through its view and layouts.
///
/// `ToolBlocPage` puts one above every tool. Without one (a view drawn on
/// its own in a test) files simply have no preview.
class PagePreviewScope extends InheritedWidget {
  const PagePreviewScope({
    required this.renderer,
    required super.child,
    super.key,
  });

  final PagePreviewRenderer renderer;

  /// The nearest renderer, or null without a scope. Does not subscribe to
  /// changes, so it can be read in `initState`; the renderer never changes
  /// while a tool is open.
  static PagePreviewRenderer? maybeRead(BuildContext context) {
    return context.getInheritedWidgetOfExactType<PagePreviewScope>()?.renderer;
  }

  @override
  bool updateShouldNotify(PagePreviewScope oldWidget) => false;
}
