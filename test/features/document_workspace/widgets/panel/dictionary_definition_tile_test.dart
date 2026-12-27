import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/services/dictionary/dictionary.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('DictionaryDefinitionTile', () {
    testWidgets('looks up linked words in the definition and the examples', (
      tester,
    ) async {
      final lookups = <String>[];

      await pumpApp(
        tester,
        DictionaryDefinitionTile(
          index: 2,
          definition: const DictionaryDefinition(
            definition: 'A book of accounts.',
            examples: ['Check the ledger.'],
          ),
          onLookup: lookups.add,
        ),
      );

      final html = tester.widgetList<HtmlWidget>(find.byType(HtmlWidget));
      expect(html.map((widget) => widget.html), [
        '2. A book of accounts.',
        '"Check the ledger."',
      ]);

      for (final widget in html) {
        expect(await widget.onTapUrl!('/wiki/account_book#English'), isTrue);
        // Handled, so it does not open a browser, but not a word.
        expect(await widget.onTapUrl!('https://example.com'), isTrue);
      }
      expect(lookups, ['account book', 'account book']);
    });
  });

  group('extractWiktionaryWord', () {
    test('reads the word from a relative wiki link', () {
      expect(extractWiktionaryWord('/wiki/ledger'), 'ledger');
      expect(extractWiktionaryWord('/wiki/ice_cream#Noun'), 'ice cream');
      expect(extractWiktionaryWord('/wiki/caf%C3%A9'), 'café');
    });

    test('is null for any other link', () {
      expect(extractWiktionaryWord('https://example.com'), isNull);
      expect(extractWiktionaryWord('/wiki/'), isNull);
      expect(extractWiktionaryWord('/wiki/#Noun'), isNull);
    });
  });
}
