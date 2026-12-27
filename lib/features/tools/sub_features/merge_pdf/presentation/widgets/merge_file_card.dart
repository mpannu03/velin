import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:velin/features/tools/sub_features/merge_pdf/models/models.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/presentation/widgets/merge_page_strip.dart';
import 'package:velin/features/tools/widgets/widgets.dart';
import 'package:velin/l10n/app_localizations.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// One file to merge: its name, the pages to keep as text and as pictures to
/// click, and the buttons that move or remove it.
class MergeFileCard extends StatelessWidget {
  const MergeFileCard({
    required this.input,
    required this.index,
    required this.onSelectionChanged,
    required this.onPageToggled,
    required this.onPagesCounted,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
    super.key,
  });

  final MergePdfToolInput input;

  /// Position in the reorderable list, for the drag handle.
  final int index;

  final ValueChanged<String> onSelectionChanged;
  final ValueChanged<int> onPageToggled;
  final ValueChanged<int> onPagesCounted;

  /// `null` when the file is already first (or last).
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback onRemove;

  static const _fieldWidth = 180.0;

  /// Below this width the pages field moves to its own row.
  static const _narrowWidth = 520.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < _narrowWidth;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                children: [
                  _DragHandle(index: index),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _FileTitle(input: input)),
                  if (!isNarrow) ...[
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(width: _fieldWidth, child: _pagesField(l10n)),
                  ],
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    onPressed: onMoveUp,
                    tooltip: l10n.toolsMoveFileUp,
                    icon: const Icon(Icons.arrow_upward, size: 18),
                  ),
                  IconButton(
                    onPressed: onMoveDown,
                    tooltip: l10n.toolsMoveFileDown,
                    icon: const Icon(Icons.arrow_downward, size: 18),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    tooltip: l10n.toolsRemoveFile,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
              if (isNarrow) _pagesField(l10n),
              MergePageStrip(
                filePath: input.filePath,
                // While the typed pages make no sense, no page is dimmed.
                keptPages: input.pages?.toSet(),
                onPageToggled: onPageToggled,
                onPagesCounted: onPagesCounted,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pagesField(AppLocalizations l10n) {
    return PageSelectionField(
      fieldKey: ValueKey('pages-${input.filePath}'),
      value: input.selectionText,
      labelText: l10n.toolsMergePagesField,
      hintText: input.pageCount == null
          ? l10n.toolsMergePagesAll
          : l10n.toolsMergePagesNone,
      onChanged: onSelectionChanged,
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return ReorderableDragStartListener(
      index: index,
      child: Tooltip(
        message: context.l10n.toolsReorderFile,
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: Icon(
            Icons.drag_indicator,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// The file's name over how many of its pages are kept.
class _FileTitle extends StatelessWidget {
  const _FileTitle({required this.input});

  final MergePdfToolInput input;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final total = input.pageCount;
    final kept = input.pages?.length;

    final summary = switch ((kept, total)) {
      (_, null) => null,
      (null, _) => l10n.toolsMergeCheckPages,
      (final kept?, final total?) when kept == total =>
        l10n.toolsPreviewPageCount(total),
      (final kept?, final total?) => l10n.toolsMergePagesOf(kept, total),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: input.filePath,
          child: Text(
            p.basenameWithoutExtension(input.filePath),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (summary != null)
          Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: input.hasInvalidSelection
                  ? colors.error
                  : colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
