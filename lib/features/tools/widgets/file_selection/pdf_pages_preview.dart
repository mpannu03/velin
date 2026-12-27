import 'package:material_ui/material_ui.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/features/tools/widgets/file_selection/page_preview_builder.dart';
import 'package:velin/features/tools/widgets/file_selection/page_thumbnail.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// A grid of the first pages of the PDF at [filePath], so the user can see
/// what a tool is about to work on.
///
/// Only the first [maxPages] pages are rendered, small, to keep memory low
/// on long documents; the rest are summed up in a "+N more pages" line.
/// The pages come from the renderer in the `PagePreviewScope` above.
class PdfPagesPreview extends StatelessWidget {
  const PdfPagesPreview({required this.filePath, super.key});

  final String filePath;

  static const maxPages = 24;
  static const pageWidth = 112.0;

  @override
  Widget build(BuildContext context) {
    return PagePreviewBuilder(
      filePath: filePath,
      builder: (context, document, {required failed}) {
        if (failed) return _MutedText(context.l10n.toolsPreviewUnavailable);
        if (document == null) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return _PageGrid(filePath: filePath, document: document);
      },
    );
  }
}

class _PageGrid extends StatelessWidget {
  const _PageGrid({required this.filePath, required this.document});

  final String filePath;
  final PagePreviewDocument document;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final pageCount = document.pageCount;
    final shown = pageCount.clamp(0, PdfPagesPreview.maxPages);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MutedText(l10n.toolsPreviewPageCount(pageCount)),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            for (var page = 1; page <= shown; page++)
              Semantics(
                key: ValueKey((filePath, page)),
                label: l10n.commonPageNumber(page),
                child: Column(
                  children: [
                    PageThumbnail(
                      document: document,
                      page: page,
                      width: PdfPagesPreview.pageWidth,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ExcludeSemantics(
                      child: Text(
                        '$page',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (pageCount > shown) ...[
          const SizedBox(height: AppSpacing.md),
          _MutedText(l10n.toolsPreviewMorePages(pageCount - shown)),
        ],
      ],
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
