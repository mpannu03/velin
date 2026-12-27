import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/utils/utils.dart';

/// One open document on the window frame. The selected tab takes the
/// content's colour, so it reads as part of the sheet below.
class ReaderDocumentTab extends StatefulWidget {
  const ReaderDocumentTab({
    super.key,
    required this.document,
    required this.isSelected,
    required this.onSelected,
    required this.onClosed,
    this.maxWidth = 226,
  });

  final Document document;
  final bool isSelected;
  final ValueChanged<Document> onSelected;
  final ValueChanged<Document> onClosed;
  final double maxWidth;

  @override
  State<ReaderDocumentTab> createState() => _ReaderDocumentTabState();
}

class _ReaderDocumentTabState extends State<ReaderDocumentTab> {
  @override
  void initState() {
    super.initState();
    if (widget.isSelected) _scrollIntoView();
  }

  @override
  void didUpdateWidget(ReaderDocumentTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) _scrollIntoView();
  }

  /// With many tabs open, the selected one may be scrolled out of sight.
  void _scrollIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      for (final policy in [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(context, alignmentPolicy: policy);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = AppPalette.of(context);
    final foreground = widget.isSelected
        ? colorScheme.onSurface
        : palette.onFrame;

    final fileName = fileNameFromPath(widget.document.path);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.maxWidth),
      child: Tooltip(
        message: widget.document.path,
        waitDuration: const Duration(seconds: 1),
        child: Material(
          color: widget.isSelected ? colorScheme.surface : Colors.transparent,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => widget.onSelected(widget.document),
            hoverColor: foreground.withValues(alpha: 0.1),
            focusColor: foreground.withValues(alpha: 0.2),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.md,
                end: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: widget.isSelected ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    onPressed: () => widget.onClosed(widget.document),
                    icon: const Icon(Icons.close, size: 14),
                    tooltip: context.l10n.commonClose,
                    padding: EdgeInsets.zero,
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(24),
                      minimumSize: const Size.square(24),
                      foregroundColor: foreground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
