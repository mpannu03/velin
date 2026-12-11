import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/services/dictionary/dictionary.dart';

/// A trimmed response of the Wiktionary REST `page/definition` endpoint.
const Map<String, List<Object>> _bookResponse = {
  'en': [
    {
      'partOfSpeech': 'Noun',
      'language': 'English',
      'definitions': [
        {
          'definition': 'A collection of sheets of paper bound together.',
          'examples': ['She read a book.'],
        },
      ],
    },
    {
      'partOfSpeech': 'Verb',
      'language': 'English',
      'definitions': [
        {'definition': 'To reserve.'},
      ],
    },
  ],
  'nl': [
    {
      'partOfSpeech': 'Noun',
      'language': 'Dutch',
      'definitions': [
        {'definition': 'beech'},
      ],
    },
  ],
  // Entries without parts of speech are skipped.
  'other': <Object>[],
};

void main() {
  late http.Request lastRequest;

  WiktionaryService serviceAnswering(http.Response response) {
    return WiktionaryService(
      client: MockClient((request) async {
        lastRequest = request;
        return response;
      }),
    );
  }

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  AppFailure failureOf(Result<DictionaryEntry> result) =>
      (result as Failure<DictionaryEntry>).failure;

  test('parses languages, parts of speech and definitions', () async {
    final service = serviceAnswering(json(_bookResponse));

    final entry =
        (await service.lookup('book') as Success<DictionaryEntry>).data;

    expect(entry.word, 'book');
    expect(entry.languages.map((l) => (l.code, l.name)), [
      ('en', 'English'),
      ('nl', 'Dutch'),
    ]);
    final english = entry.languages.first.partsOfSpeech;
    expect(english.map((p) => p.name), ['Noun', 'Verb']);
    expect(
      english.first.definitions.single.definition,
      'A collection of sheets of paper bound together.',
    );
    expect(english.first.definitions.single.examples, ['She read a book.']);
    expect(english.last.definitions.single.examples, isEmpty);
  });

  test('trims and encodes the word and identifies itself', () async {
    final service = serviceAnswering(json(_bookResponse));

    await service.lookup('  ice cream ');

    expect(
      lastRequest.url.toString(),
      'https://en.wiktionary.org/api/rest_v1/page/definition/ice%20cream',
    );
    expect(lastRequest.headers['User-Agent'], startsWith('Velin/'));
  });

  test('a blank word is not found, without a request', () async {
    var called = false;
    final service = WiktionaryService(
      client: MockClient((_) async {
        called = true;
        return http.Response('', 200);
      }),
    );

    final result = await service.lookup('   ');

    expect(failureOf(result), isA<DictionaryEntryNotFoundFailure>());
    expect(called, isFalse);
  });

  test('404 means the word is not in the dictionary', () async {
    final result = await serviceAnswering(json({}, 404)).lookup('qwzx');

    expect(
      failureOf(result),
      isA<DictionaryEntryNotFoundFailure>().having(
        (f) => f.word,
        'word',
        'qwzx',
      ),
    );
  });

  test('other error statuses are server failures', () async {
    final result = await serviceAnswering(json({}, 503)).lookup('book');

    expect(
      failureOf(result),
      isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 503),
    );
  });

  test('a body that is not a JSON object is a server failure', () async {
    for (final body in ['not json', '[1, 2]']) {
      final result = await serviceAnswering(http.Response(body, 200))
          .lookup('book');

      expect(failureOf(result), isA<ServerFailure>(), reason: body);
    }
  });

  test('a network error becomes a NetworkFailure', () async {
    final service = WiktionaryService(
      client: MockClient((_) => throw http.ClientException('offline')),
    );

    expect(failureOf(await service.lookup('book')), isA<NetworkFailure>());
  });
}
