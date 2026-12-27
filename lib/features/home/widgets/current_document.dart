import 'package:material_ui/material_ui.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/view/home_actions.dart';
import 'package:velin/features/home/widgets/home_section_title.dart';
import 'package:velin/features/home/widgets/recent_cover.dart';
import 'package:velin/features/home/widgets/recent_helpers.dart';
import 'package:velin/features/home/widgets/recent_progress_bar.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// The document read last, large: its cover, where the reader stopped and
/// the button to go on.
class CurrentDocument extends StatelessWidget {
  const CurrentDocument({
    required this.document,
    required this.isOpening,
    required this.actions,
    super.key,
  });

  final RecentDocument document;
  final bool isOpening;
  final HomeActions actions;

  static const _coverWidth = 188.0;
  static const _progressWidth = 340.0;
  static const _progressHeight = 10.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final finished = isFinished(document);
    void resume() => actions.onRecentDocumentSelected(document);

    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: isOpening ? null : resume,
            child: RecentCover(
              path: document.path,
              width: _coverWidth,
              loader: actions.thumbnailLoader,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xxl),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: document.path,
                child: Text(
                  recentFileName(document.path),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.displaySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _progressWidth),
                child: RecentProgressBar(
                  value: recentProgress(document),
                  height: _progressHeight,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                finished
                    ? l10n.homeFinishedAll(document.pageCount)
                    : l10n.homeStoppedAt(
                        document.currentPage,
                        document.pageCount,
                      ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.icon(
                    onPressed: isOpening ? null : resume,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: Text(
                      finished ? l10n.homeOpenAgain : l10n.homeKeepReading,
                    ),
                  ),
                  HomeOpenButton(
                    isOpening: isOpening,
                    onPressed: actions.onOpenDocument,
                    isPrimary: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
