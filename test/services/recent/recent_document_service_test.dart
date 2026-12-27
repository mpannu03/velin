import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/core/rendering/page_image_renderer.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/services/recent/recent.dart';

import '../../helpers/helpers.dart';

class _MockRecentRepository extends Mock implements RecentDocumentRepository;

class _MockThumbnailRepository extends Mock implements ThumbnailRepository;

class _MockPageRenderer extends Mock implements PageImageRenderer;

const _path = '/docs/a.pdf';

void main() {
  late _MockRecentRepository repository;
  late _MockThumbnailRepository thumbnails;
  late _MockPageRenderer renderer;
  late FakeSettingsRepository settings;
  late RecentDocumentService service;

  setUpAll(() {
    registerFallbackValue(
      RecentDocument(
        path: '',
        pageCount: 0,
        currentPage: 0,
        lastOpenedAt: DateTime(2026),
        documentType: DocumentType.pdf,
      ),
    );
    registerFallbackValue(File(''));
  });

  setUp(() {
    repository = _MockRecentRepository();
    thumbnails = _MockThumbnailRepository();
    renderer = _MockPageRenderer();
    settings = FakeSettingsRepository();
    service = RecentDocumentService(
      repository: repository,
      thumbnailRepository: thumbnails,
      pageRenderer: renderer,
      settings: settings,
    );

    when(() => repository.save(any())).thenAnswer((_) async {});
    when(() => repository.updateCurrentPage(any(), any()))
        .thenAnswer((_) async {});
    when(() => repository.remove(any())).thenAnswer((_) async {});
    when(() => repository.clear()).thenAnswer((_) async {});
    when(() => thumbnails.save(any(), any())).thenAnswer((_) async {});
    when(() => thumbnails.remove(any())).thenAnswer((_) async {});
    when(() => thumbnails.clear()).thenAnswer((_) async {});
  });

  Future<Result<void>> open() => service.open(
    path: _path,
    pageCount: 12,
    currentPage: 4,
    documentType: DocumentType.pdf,
  );

  void renderSucceeds() {
    when(
      () => renderer.render(
        document: any(named: 'document'),
        page: any(named: 'page'),
        output: any(named: 'output'),
        width: any(named: 'width'),
      ),
    ).thenAnswer(
      (invocation) async => Success(invocation.namedArguments[#output] as File),
    );
  }

  group('open', () {
    test('records the document', () async {
      when(() => thumbnails.get(_path))
          .thenAnswer((_) async => Success(File('/thumbs/a.png')));

      expect(await open(), const Success<void>(null));

      final saved =
          verify(() => repository.save(captureAny())).captured.single
              as RecentDocument;
      expect(saved.path, _path);
      expect(saved.pageCount, 12);
      expect(saved.currentPage, 4);
    });

    test('keeps an existing thumbnail instead of rendering', () async {
      when(() => thumbnails.get(_path))
          .thenAnswer((_) async => Success(File('/thumbs/a.png')));

      await open();

      verifyNever(
        () => renderer.render(
          document: any(named: 'document'),
          page: any(named: 'page'),
          output: any(named: 'output'),
          width: any(named: 'width'),
        ),
      );
    });

    test('renders page 1 and stores it when there is no thumbnail', () async {
      when(() => thumbnails.get(_path))
          .thenAnswer((_) async => const Success(null));
      renderSucceeds();

      await open();

      verify(
        () => renderer.render(
          document: any(named: 'document', that: _hasPath(_path)),
          page: 1,
          output: any(named: 'output'),
          width: any(named: 'width'),
        ),
      ).called(1);
      verify(() => thumbnails.save(_path, any())).called(1);
    });

    test('a failed render still opens the document', () async {
      when(() => thumbnails.get(_path))
          .thenAnswer((_) async => const Success(null));
      when(
        () => renderer.render(
          document: any(named: 'document'),
          page: any(named: 'page'),
          output: any(named: 'output'),
          width: any(named: 'width'),
        ),
      ).thenAnswer((_) async => const Failure(UnexpectedFailure()));

      expect(await open(), const Success<void>(null));
      verifyNever(() => thumbnails.save(any(), any()));
    });

    test('a failed save is returned and skips the thumbnail', () async {
      when(() => repository.save(any()))
          .thenThrow(const FileSystemException('disk full'));

      expect(await open(), isA<Failure<void>>());
      verifyNever(() => thumbnails.get(any()));
    });
  });

  group('pageChanged', () {
    test('saves only the last page after the user stops paging', () {
      fakeAsync((async) {
        service
          ..pageChanged(path: _path, currentPage: 2)
          ..pageChanged(path: _path, currentPage: 3);
        async.elapse(const Duration(milliseconds: 400));
        service.pageChanged(path: _path, currentPage: 5);

        async.elapse(const Duration(milliseconds: 400));
        verifyNever(() => repository.updateCurrentPage(any(), any()));

        async.elapse(const Duration(milliseconds: 200));
        verify(() => repository.updateCurrentPage(_path, 5)).called(1);
      });
    });

    test('flush saves the pending page at once, and only once', () {
      fakeAsync((async) {
        service.pageChanged(path: _path, currentPage: 7);

        unawaited(service.flush(_path));
        async
          ..flushMicrotasks()
          ..elapse(const Duration(seconds: 1));

        verify(() => repository.updateCurrentPage(_path, 7)).called(1);
      });
    });

    test('remove drops a pending page', () {
      fakeAsync((async) {
        service.pageChanged(path: _path, currentPage: 7);

        unawaited(service.remove(_path));
        async.elapse(const Duration(seconds: 1));

        verifyNever(() => repository.updateCurrentPage(any(), any()));
        verify(() => repository.remove(_path)).called(1);
        verify(() => thumbnails.remove(_path)).called(1);
      });
    });

    test('clear drops every pending page', () {
      fakeAsync((async) {
        service
          ..pageChanged(path: _path, currentPage: 7)
          ..pageChanged(path: '/docs/b.pdf', currentPage: 2);

        unawaited(service.clear());
        async.elapse(const Duration(seconds: 1));

        verifyNever(() => repository.updateCurrentPage(any(), any()));
        verify(() => repository.clear()).called(1);
      });
    });
  });

  test('records nothing while remembering is turned off', () {
    settings.current = const AppSettings(rememberRecents: false);

    fakeAsync((async) {
      unawaited(open());
      service.pageChanged(path: _path, currentPage: 7);
      async.elapse(const Duration(seconds: 1));
      unawaited(service.flush(_path));
      async.flushMicrotasks();
    });

    verifyNever(() => repository.save(any()));
    verifyNever(() => repository.updateCurrentPage(any(), any()));
    verifyNever(() => thumbnails.get(any()));
  });

  test('clear forgets the documents and their thumbnails', () async {
    expect(await service.clear(), isA<Success<void>>());

    verify(() => repository.clear()).called(1);
    verify(() => thumbnails.clear()).called(1);
  });

  test('clear reports thumbnails that could not be deleted', () async {
    when(() => thumbnails.clear())
        .thenAnswer((_) async => throw const FileSystemException('locked'));

    expect(await service.clear(), isA<Failure<void>>());
    verify(() => repository.clear()).called(1);
  });

  test('remove and clear never throw', () async {
    when(() => repository.remove(any()))
        .thenThrow(const FileSystemException('locked'));
    when(() => repository.clear()).thenThrow(const FileSystemException('x'));

    await expectLater(service.remove(_path), completes);
    await expectLater(service.clear(), completes);
  });
}

Matcher _hasPath(String path) =>
    isA<File>().having((file) => file.path, 'path', path);
