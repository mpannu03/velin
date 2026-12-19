import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/models/models.dart';

void main() {
  group('SearchState', () {
    const result = TextSearchResult(index: 0, pageNumber: 2, text: 'revenue');
    const searching = SearchState(
      query: 'revenue',
      results: [result],
      isLoading: true,
      currentIndex: 0,
    );

    test('starts empty', () {
      const empty = SearchState();

      expect(empty.query, isNull);
      expect(empty.results, isEmpty);
      expect(empty.isLoading, isFalse);
      expect(empty.currentIndex, isNull);
    });

    test('copyWith keeps every field it is not given', () {
      expect(searching.copyWith(), searching);
      expect(searching.copyWith(isLoading: false).query, 'revenue');
      expect(searching.copyWith(isLoading: false).currentIndex, 0);
    });

    test('copyWith clears a nullable field set to null', () {
      final cleared = searching.copyWith(query: null, currentIndex: null);

      expect(cleared.query, isNull);
      expect(cleared.currentIndex, isNull);
      expect(cleared.results, [result]);
    });

    test('equal by value', () {
      expect(
        searching,
        const SearchState(
          query: 'revenue',
          results: [result],
          isLoading: true,
          currentIndex: 0,
        ),
      );
      expect(searching, isNot(searching.copyWith(currentIndex: 1)));
    });
  });
}
