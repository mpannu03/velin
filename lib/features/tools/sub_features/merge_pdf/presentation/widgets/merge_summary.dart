import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/models/models.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// What the merge will give: how many pages from how many files, and how
/// much each file adds.
class MergeSummary extends StatelessWidget {
  const MergeSummary({
    required this.inputs,
    required this.totalPages,
    super.key,
  });

  final List<MergePdfToolInput> inputs;

  /// `null` while a file's pages are not known; then files are counted.
  final int? totalPages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final total = totalPages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${total ?? inputs.length}', style: theme.textTheme.displaySmall),
        Text(
          total == null
              ? l10n.toolsMergeFiles(inputs.length)
              : l10n.toolsMergeFromFiles(total, inputs.length),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (total != null && total > 0) ...[
          const SizedBox(height: AppSpacing.lg),
          _Shares(pages: [for (final input in inputs) ?input.pages?.length]),
        ],
      ],
    );
  }
}

/// One bar cut into each file's share of the pages.
class _Shares extends StatelessWidget {
  const _Shares({required this.pages});

  final List<int> pages;

  static const _height = 14.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tones = [
      colors.primary,
      colors.inversePrimary,
      colors.onSurfaceVariant,
    ];

    return SizedBox(
      height: _height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xxs,
        children: [
          for (final (index, count) in pages.indexed)
            if (count > 0)
              Expanded(
                flex: count,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tones[index % tones.length],
                    borderRadius: BorderRadius.circular(AppRadius.page),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
