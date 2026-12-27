import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/services/dictionary/dictionary.dart';

import '../../../../helpers/helpers.dart';

void main() {
  testWidgets('DictionaryEntryDetails shows the word, languages, parts of '
      'speech and numbered definitions', (tester) async {
    await pumpApp(
      tester,
      DictionaryEntryDetails(
        entry: const DictionaryEntry(
          word: 'ledger',
          languages: [
            DictionaryLanguage(
              code: 'en',
              name: 'English',
              partsOfSpeech: [
                DictionaryPartOfSpeech(
                  name: 'Noun',
                  definitions: [
                    DictionaryDefinition(definition: 'First', examples: []),
                    DictionaryDefinition(definition: 'Second', examples: []),
                  ],
                ),
              ],
            ),
          ],
        ),
        onLookup: (_) {},
      ),
    );

    expect(find.text('ledger'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Noun'), findsOneWidget);
    expect(
      tester
          .widgetList<DictionaryDefinitionTile>(
            find.byType(DictionaryDefinitionTile),
          )
          .map((tile) => (tile.index, tile.definition.definition)),
      [(1, 'First'), (2, 'Second')],
    );
  });
}
