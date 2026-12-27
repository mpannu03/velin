import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/services/dictionary/dictionary.dart';
import 'package:velin/shared/theme/theme.dart';

/// One numbered definition with its examples. Linked words look themselves
/// up through [onLookup].
class DictionaryDefinitionTile extends StatelessWidget {
  const DictionaryDefinitionTile({
    super.key,
    required this.index,
    required this.definition,
    required this.onLookup,
  });

  final int index;
  final DictionaryDefinition definition;
  final ValueChanged<String> onLookup;

  /// Looks up a linked word. Always handles the tap, so no link opens a
  /// browser.
  bool _onTapUrl(String url) {
    final word = extractWiktionaryWord(url);
    if (word != null) onLookup(word);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HtmlWidget('$index. ${definition.definition}', onTapUrl: _onTapUrl),
          for (final example in definition.examples)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.sm,
                top: AppSpacing.xxs,
              ),
              child: Container(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: theme.colorScheme.outlineVariant,
                      width: 2,
                    ),
                  ),
                ),
                child: HtmlWidget(
                  '"$example"',
                  onTapUrl: _onTapUrl,
                  textStyle: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The word a relative Wiktionary link such as `/wiki/some_word#English`
/// points to, or null for any other link.
String? extractWiktionaryWord(String href) {
  if (!href.startsWith('/wiki/')) {
    return null;
  }

  final path = href.substring('/wiki/'.length);
  final title = path.split('#').first;

  if (title.isEmpty) {
    return null;
  }

  return Uri.decodeComponent(title.replaceAll('_', ' '));
}
