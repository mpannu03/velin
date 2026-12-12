import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/features/tools/tools.dart';

class MockHomeBloc extends MockBloc<HomeEvent, HomeState> implements HomeBloc;

class MockThumbnailRepository extends Mock implements ThumbnailRepository;

void main() {
  late MockHomeBloc bloc;
  late MockThumbnailRepository thumbnails;
  late List<String> routes;
  late HomeActions actions;

  setUpAll(() => registerFallbackValue(const HomeStarted()));

  setUp(() {
    bloc = MockHomeBloc();
    thumbnails = MockThumbnailRepository();
    routes = [];
    actions = HomeActions.of(
      bloc,
      navigate: routes.add,
      thumbnails: thumbnails,
    );
  });

  group('HomeActions.of', () {
    test('sends opening a document to the bloc', () {
      final recent = RecentDocument(
        path: '/a.pdf',
        pageCount: 3,
        currentPage: 1,
        lastOpenedAt: DateTime(2026),
        documentType: DocumentType.pdf,
      );

      actions
        ..onOpenDocument()
        ..onRecentDocumentSelected(recent);

      verify(() => bloc.add(const HomeOpenRequested())).called(1);
      verify(() => bloc.add(any(that: isA<HomeRecentDocumentSelected>())))
          .called(1);
    });

    test('navigates to the tools and to a chosen tool', () {
      actions
        ..onBrowseTools()
        ..onToolSelected(ToolRegistry.mergePdf);

      expect(routes, ['/tools', ToolRegistry.mergePdf.route]);
    });

    test('loads a cover from the thumbnail repository', () async {
      final file = File('/cover.png');
      when(() => thumbnails.get('/a.pdf'))
          .thenAnswer((_) async => Success(file));

      expect(await actions.thumbnailLoader('/a.pdf'), same(file));
    });

    test('shows no cover when loading it fails', () async {
      when(() => thumbnails.get('/a.pdf'))
          .thenAnswer((_) async => const Failure(UnexpectedFailure()));

      expect(await actions.thumbnailLoader('/a.pdf'), isNull);
    });
  });
}
