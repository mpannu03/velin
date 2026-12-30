import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/core/error/app_failure.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/features/document_workspace/bloc/document_workspace_listener.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/services/recent/recent.dart';

class MockDocumentEngine extends Mock implements DocumentEngine;

class MockTextSearchCapability extends Mock implements TextSearchCapability;

class MockRecentDocumentService extends Mock implements RecentDocumentService;

void main() {
  late MockDocumentEngine engine;
  late MockTextSearchCapability textSearch;
  late MockRecentDocumentService recentDocumentService;
  late TextSearchResult result;

  DocumentWorkspaceBloc buildBloc() {
    return DocumentWorkspaceBloc(
      engine: engine,
      recentDocumentService: recentDocumentService,
    );
  }

  setUpAll(() {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(DocumentType.pdf);
  });

  setUp(() {
    engine = MockDocumentEngine();
    textSearch = MockTextSearchCapability();
    recentDocumentService = MockRecentDocumentService();

    result = const TextSearchResult(index: 0, pageNumber: 1, text: 'needle');

    when(() => engine.document)
        .thenReturn(Document(path: '/test/path.pdf', type: DocumentType.pdf));

    when(() => engine.snapshot).thenReturn(
      const DocumentEngineSnapshot(currentPage: 0, pageCount: 0, zoom: 1),
    );

    when(() => engine.capabilities)
        .thenReturn(const DocumentEngineCapabilities(textSelection: true));

    when(() => engine.textSearch).thenReturn(textSearch);

    when(() => recentDocumentService.get(any()))
        .thenAnswer((_) async => const Success<RecentDocument?>(null));

    when(
      () => recentDocumentService.open(
        path: any(named: 'path'),
        pageCount: any(named: 'pageCount'),
        currentPage: any(named: 'currentPage'),
        documentType: any(named: 'documentType'),
      ),
    ).thenAnswer((_) async => const Success<void>(null));

    when(
      () => recentDocumentService.pageChanged(
        path: any(named: 'path'),
        currentPage: any(named: 'currentPage'),
      ),
    ).thenAnswer((_) async {});

    when(() => recentDocumentService.flush(any())).thenAnswer((_) async {});
  });

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'starts with an empty loaded workspace',
    build: buildBloc,
    act: (bloc) => bloc.add(const DocumentWorkspaceStarted()),
    expect: () => [isA<DocumentWorkspaceOpening>()],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'becomes loaded when ready',
    build: buildBloc,
    seed: () => const DocumentWorkspaceOpening(initialPageNumber: 1),
    act: (bloc) => bloc.add(const DocumentWorkspaceReady()),
    expect: () => [
      isA<DocumentWorkspaceLoaded>()
          .having((state) => state.currentPage, 'currentPage', 0)
          .having((state) => state.pageCount, 'pageCount', 0)
          .having((state) => state.currentZoom, 'currentZoom', 1.0),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'shows the failure when the document does not open, and can start again',
    build: buildBloc,
    seed: () => const DocumentWorkspaceOpening(initialPageNumber: 1),
    act: (bloc) async {
      DocumentWorkspaceListener(bloc: bloc)
          .onOpenFailed(const PasswordRequiredFailure());
      await pumpEventQueue();
      bloc.add(const DocumentWorkspaceStarted());
    },
    expect: () => [
      isA<DocumentWorkspaceError>().having(
        (state) => state.failure,
        'failure',
        isA<PasswordRequiredFailure>(),
      ),
      isA<DocumentWorkspaceOpening>(),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'updates current page',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 10,
      currentPage: 1,
      currentZoom: 1,
    ),
    act: (bloc) => bloc.add(const DocumentWorkspacePageChanged(5)),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.currentPage,
        'currentPage',
        5,
      ),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'does not update current page when page changes to null',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 10,
      currentPage: 5,
      currentZoom: 1,
    ),
    act: (bloc) => bloc.add(const DocumentWorkspacePageChanged(null)),
    expect: () => const <Object>[],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'updates current zoom',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 10,
      currentZoom: 1,
      currentPage: 1,
    ),
    act: (bloc) => bloc.add(const DocumentWorkspaceZoomChanged(1.5)),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.currentZoom,
        'currentZoom',
        1.5,
      ),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'selects a panel',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
    ),
    act: (bloc) =>
        bloc.add(const DocumentWorkspacePanelSelected(WorkspacePanel.search)),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.selectedPanel,
        'selectedPanel',
        WorkspacePanel.search,
      ),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'closes panel when selecting the already selected panel',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
      selectedPanel: WorkspacePanel.search,
    ),
    act: (bloc) =>
        bloc.add(const DocumentWorkspacePanelSelected(WorkspacePanel.search)),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.selectedPanel,
        'selectedPanel',
        null,
      ),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'closes selected panel',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
      selectedPanel: WorkspacePanel.bookmarks,
    ),
    act: (bloc) => bloc.add(const DocumentWorkspacePanelClosed()),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.selectedPanel,
        'selectedPanel',
        null,
      ),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'searches once and stores the returned results',
    setUp: () {
      when(() => textSearch.search('needle', false))
          .thenAnswer((_) => Stream.value([result]));
    },
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
    ),
    act: (bloc) => bloc.add(const DocumentWorkspaceSearch('needle', false)),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.searchState.isLoading,
        'isLoading',
        true,
      ),
      isA<DocumentWorkspaceLoaded>()
          .having((state) => state.searchState.results, 'results', [result])
          .having((state) => state.searchState.isLoading, 'isLoading', false),
    ],
    verify: (_) => verify(() => textSearch.search('needle', false)).called(1),
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'forwards a selected result to the search capability',
    setUp: () {
      when(() => textSearch.selectResult(result)).thenAnswer((_) async {});
    },
    build: buildBloc,
    seed: () => DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
      searchState: SearchState(results: [result]),
    ),
    act: (bloc) => bloc.add(DocumentWorkspaceSelectSearch(result)),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.searchState.currentIndex,
        'currentIndex',
        result.index,
      ),
    ],
    verify: (_) => verify(() => textSearch.selectResult(result)).called(1),
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'clears search',
    setUp: () {
      when(() => textSearch.clear()).thenAnswer((_) async {});
    },
    build: buildBloc,
    seed: () => DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
      searchState: SearchState(
        query: 'needle',
        results: [result],
        currentIndex: 0,
      ),
    ),
    act: (bloc) => bloc.add(const DocumentWorkspaceClearSearch()),
    expect: () => [
      isA<DocumentWorkspaceLoaded>().having(
        (state) => state.searchState,
        'searchState',
        const SearchState(),
      ),
    ],
    verify: (_) {
      verify(() => textSearch.clear()).called(1);
    },
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'text selected while the dictionary panel is open asks for a lookup, '
    'again for the same text',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
      selectedPanel: WorkspacePanel.dictionary,
    ),
    act: (bloc) => bloc
      ..add(const DocumentWorkspaceTextSelected('ledger'))
      ..add(const DocumentWorkspaceTextSelected('ledger')),
    expect: () => [
      for (final id in [1, 2])
        isA<DocumentWorkspaceLoaded>()
            .having(
              (state) => state.selectedPanel,
              'selectedPanel',
              WorkspacePanel.dictionary,
            )
            .having(
              (state) => state.dictionaryLookupRequest,
              'dictionaryLookupRequest',
              DictionaryLookupRequest(id: id, text: 'ledger'),
            ),
    ],
  );

  blocTest<DocumentWorkspaceBloc, DocumentWorkspaceState>(
    'selecting text without the dictionary panel, or blank text, asks for '
    'no lookup',
    build: buildBloc,
    seed: () => const DocumentWorkspaceLoaded(
      pageCount: 1,
      currentZoom: 1,
      currentPage: 1,
    ),
    act: (bloc) => bloc
      ..add(const DocumentWorkspaceTextSelected('ledger'))
      ..add(const DocumentWorkspacePanelSelected(WorkspacePanel.dictionary))
      ..add(const DocumentWorkspaceTextSelected('  ')),
    expect: () => [
      isA<DocumentWorkspaceLoaded>()
          .having(
            (state) => state.selectedPanel,
            'selectedPanel',
            WorkspacePanel.dictionary,
          )
          .having(
            (state) => state.dictionaryLookupRequest,
            'dictionaryLookupRequest',
            null,
          ),
    ],
  );
}
