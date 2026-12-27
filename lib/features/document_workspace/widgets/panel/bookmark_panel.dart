import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/widgets/panel/empty_state_shell.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// The bookmark the reader is in: the last one starting on or before
/// [page]. Of several on that same page, the first.
Bookmark? currentBookmark(List<Bookmark> bookmarks, int? page) {
  if (page == null) return null;

  Bookmark? best;
  void visit(List<Bookmark> nodes) {
    for (final node in nodes) {
      if (node.page <= page && (best == null || node.page > best!.page)) {
        best = node;
      }
      visit(node.children);
    }
  }

  visit(bookmarks);
  return best;
}

/// The document's own table of contents, with the current part marked.
class BookmarkPanel extends StatelessWidget {
  const BookmarkPanel({
    super.key,
    required this.bookmarks,
    required this.onBookmarkSelected,
    this.currentPage,
  });

  final List<Bookmark> bookmarks;
  final ValueChanged<Bookmark> onBookmarkSelected;
  final int? currentPage;

  @override
  Widget build(BuildContext context) {
    if (bookmarks.isEmpty) {
      return EmptyStateShell(
        icon: Symbols.bookmark,
        message: context.l10n.panelBookmarkEmpty,
      );
    }

    final current = currentBookmark(bookmarks, currentPage);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final bookmark in bookmarks)
            _BookmarkNode(
              bookmark: bookmark,
              current: current,
              depth: 0,
              onSelected: onBookmarkSelected,
            ),
        ],
      ),
    );
  }
}

class _BookmarkNode extends StatefulWidget {
  const _BookmarkNode({
    required this.bookmark,
    required this.current,
    required this.depth,
    required this.onSelected,
  });

  final Bookmark bookmark;
  final Bookmark? current;
  final int depth;
  final ValueChanged<Bookmark> onSelected;

  @override
  State<_BookmarkNode> createState() => _BookmarkNodeState();
}

class _BookmarkNodeState extends State<_BookmarkNode> {
  bool _expanded = false;

  static bool _contains(Bookmark node, Bookmark? target) =>
      node == target || node.children.any((child) => _contains(child, target));

  @override
  Widget build(BuildContext context) {
    final bookmark = widget.bookmark;
    final hasChildren = bookmark.children.isNotEmpty;

    // While folded, a part stands in for the sections inside it.
    final isCurrent =
        widget.current != null &&
        (_expanded
            ? bookmark == widget.current
            : _contains(bookmark, widget.current));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BookmarkRow(
          bookmark: bookmark,
          depth: widget.depth,
          isCurrent: isCurrent,
          isExpanded: hasChildren ? _expanded : null,
          onTap: () => widget.onSelected(bookmark),
          onToggle: () => setState(() => _expanded = !_expanded),
        ),
        if (hasChildren)
          ClipRect(
            child: AnimatedAlign(
              alignment: Alignment.topCenter,
              heightFactor: _expanded ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final child in bookmark.children)
                    _BookmarkNode(
                      bookmark: child,
                      current: widget.current,
                      depth: widget.depth + 1,
                      onSelected: widget.onSelected,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BookmarkRow extends StatelessWidget {
  const _BookmarkRow({
    required this.bookmark,
    required this.depth,
    required this.isCurrent,
    required this.isExpanded,
    required this.onTap,
    required this.onToggle,
  });

  final Bookmark bookmark;
  final int depth;
  final bool isCurrent;

  /// `null` when there is nothing to unfold.
  final bool? isExpanded;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  static const _minHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final color = isCurrent ? palette.onMarker : theme.colorScheme.onSurface;

    return Material(
      color: isCurrent ? palette.marker : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                SizedBox(width: depth * AppSpacing.lg),
                Expanded(
                  child: Text(
                    bookmark.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: isCurrent ? FontWeight.w600 : null,
                    ),
                  ),
                ),
                if (isExpanded case final expanded?)
                  IconButton(
                    icon: Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: color,
                    ),
                    onPressed: onToggle,
                  ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${bookmark.page}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isCurrent
                        ? palette.onMarker
                        : theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
