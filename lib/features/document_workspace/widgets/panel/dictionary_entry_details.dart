import 'package:material_ui/material_ui.dart';
import 'package:velin/features/document_workspace/widgets/panel/dictionary_definition_tile.dart';
import 'package:velin/services/dictionary/dictionary.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// A dictionary entry: its languages, parts of speech and definitions.
class DictionaryEntryDetails extends StatelessWidget {
  const DictionaryEntryDetails({
    super.key,
    required this.entry,
    required this.onLookup,
  });

  final DictionaryEntry entry;
  final ValueChanged<String> onLookup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      children: [
        Text(entry.word, style: theme.textTheme.headlineMedium),
        for (final language in entry.languages)
          _LanguageSection(language: language, onLookup: onLookup),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Text(
            context.l10n.panelDictionaryEmpty,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection({required this.language, required this.onLookup});

  final DictionaryLanguage language;
  final ValueChanged<String> onLookup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            0,
            AppSpacing.md,
            0,
            AppSpacing.xs,
          ),
          child: Text(language.name, style: theme.textTheme.titleSmall),
        ),
        for (final pos in language.partsOfSpeech)
          _PartOfSpeechSection(partOfSpeech: pos, onLookup: onLookup),
      ],
    );
  }
}

class _PartOfSpeechSection extends StatelessWidget {
  const _PartOfSpeechSection({
    required this.partOfSpeech,
    required this.onLookup,
  });

  final DictionaryPartOfSpeech partOfSpeech;
  final ValueChanged<String> onLookup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            partOfSpeech.name,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < partOfSpeech.definitions.length; i++)
            DictionaryDefinitionTile(
              index: i + 1,
              definition: partOfSpeech.definitions[i],
              onLookup: onLookup,
            ),
        ],
      ),
    );
  }
}
