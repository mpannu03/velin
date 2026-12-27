import 'package:material_ui/material_ui.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/features/tools/widgets/widgets.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// Every page of a file in a row to scroll through; clicking one leaves it
/// out of the merge or takes it back in. Only pages in sight are rendered.
class MergePageStrip extends StatelessWidget {
  const MergePageStrip({
    required this.filePath,
    required this.keptPages,
    required this.onPageToggled,
    required this.onPagesCounted,
    super.key,
  });

  final String filePath;

  /// The pages that are kept, or `null` when that is not known.
  final Set<int>? keptPages;
  final ValueChanged<int> onPageToggled;
  final ValueChanged<int> onPagesCounted;

  static const _pageHeight = 84.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelSmall!;
    final labelHeight =
        MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
        (labelStyle.height ?? 1.5);

    return PagePreviewBuilder(
      filePath: filePath,
      onOpened: (document) => onPagesCounted(document.pageCount),
      builder: (context, document, {required failed}) {
        if (failed) {
          return HelperText(context.l10n.toolsPreviewUnavailable);
        }

        return SizedBox(
          // Fonts round their line height up, so the label gets a whole
          // pixel and a little spare room.
          height:
              _pageHeight +
              labelHeight.ceilToDouble() +
              AppSpacing.lg +
              AppSpacing.xxs,
          child: document == null
              ? const Center(child: CircularProgressIndicator())
              : _Pages(
                  document: document,
                  keptPages: keptPages,
                  onPageToggled: onPageToggled,
                ),
        );
      },
    );
  }
}

class _Pages extends StatefulWidget {
  const _Pages({
    required this.document,
    required this.keptPages,
    required this.onPageToggled,
  });

  final PagePreviewDocument document;
  final Set<int>? keptPages;
  final ValueChanged<int> onPageToggled;

  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Always visible: a mouse wheel scrolls the page, not this row.
    return Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      child: ListView.separated(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        itemCount: widget.document.pageCount,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final page = index + 1;
          return _PageButton(
            document: widget.document,
            page: page,
            isKept: widget.keptPages?.contains(page) ?? true,
            onPressed: () => widget.onPageToggled(page),
          );
        },
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.document,
    required this.page,
    required this.isKept,
    required this.onPressed,
  });

  final PagePreviewDocument document;
  final int page;
  final bool isKept;
  final VoidCallback onPressed;

  /// Very wide or narrow pages are cropped to a usable button.
  static const _minWidth = 40.0;
  static const _maxWidth = 150.0;
  static const _leftOutOpacity = 0.4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final width = (MergePageStrip._pageHeight * document.aspectRatio(page))
        .clamp(_minWidth, _maxWidth);

    return Semantics(
      button: true,
      toggled: isKept,
      label: context.l10n.commonPageNumber(page),
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Column(
          children: [
            Container(
              height: MergePageStrip._pageHeight,
              width: width,
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              foregroundDecoration: BoxDecoration(
                border: Border.all(
                  color: isKept ? colors.primary : Colors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Opacity(
                opacity: isKept ? 1 : _leftOutOpacity,
                child: PageThumbnail(
                  document: document,
                  page: page,
                  width: width,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '$page',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                decoration: isKept ? null : TextDecoration.lineThrough,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
