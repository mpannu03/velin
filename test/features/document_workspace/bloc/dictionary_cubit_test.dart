import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/error/app_failure.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/services/dictionary/dictionary.dart';
import 'package:velin/shared/effects/effects.dart';

class MockDictionaryService extends Mock implements DictionaryService;

class MockAppEffectController extends Mock implements AppEffectController;

void main() {
  const ledger = DictionaryEntry(word: 'ledger', languages: []);
  const ink = DictionaryEntry(word: 'ink', languages: []);
  const failure = DictionaryEntryNotFoundFailure('ledger');

  late MockDictionaryService service;
  late MockAppEffectController effects;

  setUpAll(() => registerFallbackValue(failure));

  setUp(() {
    service = MockDictionaryService();
    effects = MockAppEffectController();
  });

  DictionaryCubit buildCubit() =>
      DictionaryCubit(dictionaryService: service, appEffectController: effects);

  /// Makes the lookup of [word] wait for the returned completer.
  Completer<Result<DictionaryEntry>> holdLookup(String word) {
    final completer = Completer<Result<DictionaryEntry>>();
    when(() => service.lookup(word)).thenAnswer((_) => completer.future);
    return completer;
  }

  group('DictionaryCubit', () {
    blocTest<DictionaryCubit, DictionaryState>(
      'looks the trimmed text up and shows the entry',
      setUp: () =>
          when(() => service.lookup('ledger'))
              .thenAnswer((_) async => const Success(ledger)),
      build: buildCubit,
      act: (cubit) => cubit.lookup(' ledger '),
      expect: () => const [
        DictionaryState(query: ' ledger ', isLoading: true),
        DictionaryState(query: ' ledger ', result: ledger),
      ],
      verify: (_) => verifyNever(() => effects.notifyFailure(any())),
    );

    blocTest<DictionaryCubit, DictionaryState>(
      'ignores blank text',
      build: buildCubit,
      act: (cubit) => cubit.lookup('  '),
      expect: () => const <DictionaryState>[],
      verify: (_) => verifyNever(() => service.lookup(any())),
    );

    blocTest<DictionaryCubit, DictionaryState>(
      'reports a failed lookup and shows no entry',
      setUp: () =>
          when(() => service.lookup('ledger'))
              .thenAnswer((_) async => const Failure(failure)),
      build: buildCubit,
      act: (cubit) => cubit.lookup('ledger'),
      expect: () => const [
        DictionaryState(query: 'ledger', isLoading: true),
        DictionaryState(query: 'ledger'),
      ],
      verify: (_) => verify(() => effects.notifyFailure(failure)).called(1),
    );

    test('a slow earlier lookup never replaces a newer one', () async {
      final slow = holdLookup('ledger');
      final fast = holdLookup('ink');
      final cubit = buildCubit();
      addTearDown(cubit.close);

      final first = cubit.lookup('ledger');
      final second = cubit.lookup('ink');
      fast.complete(const Success(ink));
      await second;
      slow.complete(const Failure(failure));
      await first;

      expect(cubit.state, const DictionaryState(query: 'ink', result: ink));
      verifyNever(() => effects.notifyFailure(any()));
    });

    test('clear empties the panel and drops the lookup in flight', () async {
      final pending = holdLookup('ledger');
      final cubit = buildCubit();
      addTearDown(cubit.close);

      final lookup = cubit.lookup('ledger');
      cubit.clear();
      pending.complete(const Success(ledger));
      await lookup;

      expect(cubit.state, const DictionaryState(query: ''));
    });

    test('a lookup that ends after close is dropped', () async {
      final pending = holdLookup('ledger');
      final cubit = buildCubit();

      final lookup = cubit.lookup('ledger');
      await cubit.close();
      pending.complete(const Failure(failure));

      await expectLater(lookup, completes);
      verifyNever(() => effects.notifyFailure(any()));
    });
  });
}
