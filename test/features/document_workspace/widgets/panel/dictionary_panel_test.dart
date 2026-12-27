import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/services/dictionary/dictionary.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('DictionaryPanel', () {
    late List<String> lookups;
    late int clears;

    setUp(() {
      lookups = [];
      clears = 0;
    });

    Future<void> pumpPanel(WidgetTester tester, DictionaryState state) {
      return pumpApp(
        tester,
        DictionaryPanel(
          dictionaryState: state,
          onLookup: lookups.add,
          onClear: () => clears++,
        ),
      );
    }

    testWidgets('asks for a word when nothing was looked up', (tester) async {
      await pumpPanel(tester, const DictionaryState());

      expect(find.byIcon(Symbols.dictionary), findsOneWidget);
    });

    testWidgets('shows progress while loading', (tester) async {
      await pumpPanel(
        tester,
        const DictionaryState(query: 'ledger', isLoading: true),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('says when a word was not found', (tester) async {
      await pumpPanel(tester, const DictionaryState(query: 'ledgr'));

      expect(find.byIcon(Symbols.search_off), findsOneWidget);
    });

    testWidgets('shows the entry of a found word', (tester) async {
      await pumpPanel(
        tester,
        const DictionaryState(
          query: 'ledger',
          result: DictionaryEntry(word: 'ledger', languages: []),
        ),
      );

      expect(find.byType(DictionaryEntryDetails), findsOneWidget);
    });

    testWidgets('looks up the trimmed text that was entered', (tester) async {
      await pumpPanel(tester, const DictionaryState());

      await tester.enterText(find.byType(TextField), ' ledger ');
      await tester.testTextInput.receiveAction(TextInputAction.search);

      expect(lookups, ['ledger']);
      expect(clears, 0);
    });

    testWidgets('submitting blank text clears', (tester) async {
      await pumpPanel(tester, const DictionaryState());

      await tester.enterText(find.byType(TextField), '  ');
      await tester.testTextInput.receiveAction(TextInputAction.search);

      expect(lookups, isEmpty);
      expect(clears, 1);
    });

    testWidgets('the clear button empties the field', (tester) async {
      await pumpPanel(tester, const DictionaryState(query: 'ledger'));

      await tester.tap(find.byIcon(Symbols.clear_all));
      await tester.pump();

      expect(clears, 1);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });
  });
}
