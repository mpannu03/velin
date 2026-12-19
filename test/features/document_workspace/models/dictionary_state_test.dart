import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/services/dictionary/dictionary.dart';

void main() {
  group('DictionaryState', () {
    const entry = DictionaryEntry(word: 'ledger', languages: []);
    const found = DictionaryState(query: 'ledger', result: entry);

    test('starts empty', () {
      const empty = DictionaryState();

      expect(empty.query, isNull);
      expect(empty.result, isNull);
      expect(empty.isLoading, isFalse);
    });

    test('copyWith keeps every field it is not given', () {
      final loading = found.copyWith(isLoading: true);

      expect(loading.query, 'ledger');
      expect(loading.result, entry);
      expect(loading.isLoading, isTrue);
      expect(found.copyWith(), found);
    });

    test('copyWith clears a nullable field set to null', () {
      final cleared = found.copyWith(result: null);

      expect(cleared.result, isNull);
      expect(cleared.query, 'ledger');
    });

    test('equal by value', () {
      expect(found, const DictionaryState(query: 'ledger', result: entry));
      expect(found, isNot(found.copyWith(query: 'ink')));
    });
  });
}
