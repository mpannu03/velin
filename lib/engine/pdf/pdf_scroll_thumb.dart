import 'package:material_ui/material_ui.dart';

/// The draggable handle of the reader's scrollbar: a slim, rounded pill in
/// the theme's muted foreground colour.
///
/// pdfrx's `PdfViewerScrollThumb` positions it and handles dragging; this
/// widget only draws it at the [size] pdfrx gives it.
class PdfScrollThumb extends StatelessWidget {
  const PdfScrollThumb({required this.size, super.key});

  final Size size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(size.shortestSide),
          ),
        ),
      ),
    );
  }
}
