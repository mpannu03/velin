import 'package:material_ui/material_ui.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/view/home_actions.dart';
import 'package:velin/features/home/widgets/recent_cover.dart';
import 'package:velin/features/home/widgets/recent_helpers.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// Small covers of the documents opened before the current one.
class RecentShelf extends StatelessWidget {
  const RecentShelf({
    required this.documents,
    required this.actions,
    super.key,
  });

  /// Most recent first, at most [maxItems].
  final List<RecentDocument> documents;
  final HomeActions actions;

  static const maxItems = 3;

  static const _itemWidth = 122.0;
  static const double _gap = AppSpacing.xl;

  /// The width of a full shelf.
  static const double width = _itemWidth * maxItems + _gap * (maxItems - 1);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, doc) in documents.take(maxItems).indexed) ...[
          if (index > 0) const SizedBox(width: _gap),
          SizedBox(
            width: _itemWidth,
            child: _ShelfItem(document: doc, actions: actions),
          ),
        ],
      ],
    );
  }
}

class _ShelfItem extends StatefulWidget {
  const _ShelfItem({required this.document, required this.actions});

  final RecentDocument document;
  final HomeActions actions;

  @override
  State<_ShelfItem> createState() => _ShelfItemState();
}

class _ShelfItemState extends State<_ShelfItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final doc = widget.document;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => widget.actions.onRecentDocumentSelected(doc),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RecentCover(
              path: doc.path,
              width: RecentShelf._itemWidth,
              loader: widget.actions.thumbnailLoader,
              isLifted: _hovered,
            ),
            const SizedBox(height: AppSpacing.md),
            Tooltip(
              message: doc.path,
              child: Text(
                recentFileName(doc.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              isFinished(doc)
                  ? l10n.homeFinished
                  : l10n.homePageProgress(doc.currentPage, doc.pageCount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
