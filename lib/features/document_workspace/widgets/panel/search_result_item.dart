import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// One place where the search text was found: the page number and the text
/// around it, with the match marked.
class SearchResultItem extends StatelessWidget {
  const SearchResultItem({
    super.key,
    required this.result,
    required this.query,
    required this.onTap,
    this.isSelected = false,
  });

  final TextSearchResult result;
  final String query;
  final VoidCallback onTap;
  final bool isSelected;

  static const _pageWidth = 32.0;

  /// The result's text cut at every match of [query], whatever its case.
  List<TextSpan> _spans(TextStyle? match) {
    final text = result.text;
    if (query.isEmpty) return [TextSpan(text: text)];

    final spans = <TextSpan>[];
    var end = 0;
    for (final found in RegExp(
      RegExp.escape(query),
      caseSensitive: false,
    ).allMatches(text)) {
      spans
        ..add(TextSpan(text: text.substring(end, found.start)))
        ..add(TextSpan(text: found[0], style: match));
      end = found.end;
    }
    return spans..add(TextSpan(text: text.substring(end)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = AppPalette.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    return Material(
      color: isSelected ? colors.surfaceContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Tooltip(
                message: context.l10n.commonPageNumber(result.pageNumber),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: textScaler.scale(_pageWidth),
                  ),
                  child: Text(
                    '${result.pageNumber}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: _spans(
                      theme.textTheme.bodyMedium?.copyWith(
                        backgroundColor: palette.marker,
                        color: palette.onMarker,
                      ),
                    ),
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
