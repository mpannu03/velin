import 'package:material_ui/material_ui.dart';
import 'package:velin/features/document_workspace/widgets/panel/dictionary_definition_tile.dart';
import 'package:velin/services/dictionary/dictionary.dart';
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
        Text(
          entry.word,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final language in entry.languages)
          _LanguageSection(language: language, onLookup: onLookup),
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
          child: Text(
            language.name,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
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
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              partOfSpeech.name.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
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
