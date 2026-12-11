import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/recent/recent_document.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/data/recent/drift/recent_database.dart';
import 'package:velin/data/recent/drift/recent_document_repository.dart';

RecentDocument _document(
  String path, {
  int currentPage = 1,
  DateTime? lastOpenedAt,
}) {
  return RecentDocument(
    path: path,
    pageCount: 10,
    currentPage: currentPage,
    // Whole seconds: drift stores date-times as Unix seconds.
    lastOpenedAt: lastOpenedAt ?? DateTime(2026, 12),
    documentType: DocumentType.pdf,
  );
}

T _data<T>(Result<T> result) => (result as Success<T>).data;

void main() {
  late RecentDatabase database;
  late DriftRecentDocumentRepository repository;

  setUpAll(() {
    // Each test opens a fresh in-memory database on purpose.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() {
    database = RecentDatabase.forTesting(NativeDatabase.memory());
    repository = DriftRecentDocumentRepository(database);
  });

  tearDown(() => database.close());

  group('get', () {
    test('is null for a path that was never saved', () async {
      expect(
        await repository.get('/a.pdf'),
        const Success<RecentDocument?>(null),
      );
    });

    test('returns what was saved', () async {
      final document = _document('/a.pdf', currentPage: 3);

      await repository.save(document);

      expect(_data(await repository.get('/a.pdf')), document);
    });
  });

  test('save replaces the entry for the same path', () async {
    await repository.save(_document('/a.pdf'));
    final reopened = _document(
      '/a.pdf',
      currentPage: 7,
      lastOpenedAt: DateTime(2026, 12, 2),
    );

    await repository.save(reopened);

    expect(_data(await repository.get('/a.pdf')), reopened);
    expect(_data(await repository.watchRecent().first), [reopened]);
  });

  test('updateCurrentPage changes only that document', () async {
    await repository.save(_document('/a.pdf'));
    await repository.save(_document('/b.pdf'));

    await repository.updateCurrentPage('/a.pdf', 5);

    expect(_data(await repository.get('/a.pdf'))?.currentPage, 5);
    expect(_data(await repository.get('/b.pdf'))?.currentPage, 1);
  });

  test('remove deletes only that document', () async {
    await repository.save(_document('/a.pdf'));
    await repository.save(_document('/b.pdf'));

    await repository.remove('/a.pdf');

    expect(_data(await repository.get('/a.pdf')), isNull);
    expect(_data(await repository.get('/b.pdf')), isNotNull);
  });

  test('clear deletes everything', () async {
    await repository.save(_document('/a.pdf'));
    await repository.save(_document('/b.pdf'));

    await repository.clear();

    expect(_data(await repository.watchRecent().first), isEmpty);
  });

  group('watchRecent', () {
    test('lists the most recently opened first, up to the limit', () async {
      await repository.save(
        _document('/old.pdf', lastOpenedAt: DateTime(2026)),
      );
      await repository.save(
        _document('/new.pdf', lastOpenedAt: DateTime(2026, 3)),
      );
      await repository.save(
        _document('/mid.pdf', lastOpenedAt: DateTime(2026, 2)),
      );

      final recent = _data(await repository.watchRecent(limit: 2).first);

      expect(recent.map((d) => d.path), ['/new.pdf', '/mid.pdf']);
    });

    test('emits again when a document is saved', () async {
      final emitted = repository.watchRecent().map(
        (result) => _data(result).map((d) => d.path).toList(),
      );

      final expectation = expectLater(
        emitted,
        emitsInOrder([
          isEmpty,
          ['/a.pdf'],
        ]),
      );
      await pumpEventQueue();
      await repository.save(_document('/a.pdf'));

      await expectation;
    });
  });

  test('watch follows one path until it is removed', () async {
    final emitted = repository
        .watch('/a.pdf')
        .map((result) => _data(result)?.currentPage);

    final expectation = expectLater(emitted, emitsInOrder([null, 1, 4, null]));
    await pumpEventQueue();
    await repository.save(_document('/a.pdf'));
    await pumpEventQueue();
    await repository.updateCurrentPage('/a.pdf', 4);
    await pumpEventQueue();
    await repository.remove('/a.pdf');

    await expectation;
  });
}
