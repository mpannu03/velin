import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/core/error/app_failure.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/l10n/app_localizations_en.dart';

import '../../../helpers/helpers.dart';

class MockDocumentEngineFactory extends Mock implements DocumentEngineFactory;

class MockDocumentEngine extends Mock implements DocumentEngine;

class MockDocumentEngineActions extends Mock implements DocumentEngineActions;

class MockDocumentWorkspaceBloc
    extends MockBloc<DocumentWorkspaceEvent, DocumentWorkspaceState>
    implements DocumentWorkspaceBloc;

class MockDictionaryCubit extends MockCubit<DictionaryState>
    implements DictionaryCubit;

void main() {
  late MockDocumentEngineFactory engineFactory;
  late MockDocumentEngine engine;
  late MockDocumentEngineActions actions;
  late MockDocumentWorkspaceBloc bloc;
  late MockDictionaryCubit dictionary;
  final document = Document(path: '/docs/a.pdf', type: DocumentType.pdf);

  setUpAll(() {
    registerFallbackValue(document);
    registerFallbackValue(const DocumentEngineConfig());
    registerFallbackValue(const DocumentWorkspaceStarted());
  });

  setUp(() async {
    engineFactory = MockDocumentEngineFactory();
    engine = MockDocumentEngine();
    actions = MockDocumentEngineActions();
    bloc = MockDocumentWorkspaceBloc();
    dictionary = MockDictionaryCubit();
    when(() => dictionary.state).thenReturn(const DictionaryState());
    when(() => dictionary.lookup(any())).thenAnswer((_) async {});

    await getIt.reset();

    getIt
      ..registerSingleton<DocumentEngineFactory>(engineFactory)
      ..registerSingleton<SettingsRepository>(
        FakeSettingsRepository(
          const AppSettings(openingZoom: OpeningZoom.wholePage),
        ),
      );

    getIt.registerFactoryParam<DocumentWorkspaceBloc, DocumentEngine, void>(
      (engine, _) => bloc,
    );

    getIt.registerFactory<DictionaryCubit>(() => dictionary);

    when(() => engineFactory.create(document)).thenReturn(engine);
    when(() => engine.capabilities)
        .thenReturn(const DocumentEngineCapabilities());
    when(() => engine.actions).thenReturn(actions);
    when(() => engine.buildViewer(config: any(named: 'config')))
        .thenReturn(const Text('Document Viewer'));

    when(() => engine.document).thenReturn(document);
    when(() => engine.snapshot).thenReturn(
      const DocumentEngineSnapshot(currentPage: 0, pageCount: 0, zoom: 1),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('shows loading indicator while workspace is initial', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(const DocumentWorkspaceInitial());
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    await pumpApp(tester, DocumentWorkspacePage(document: document));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    verify(() => bloc.add(any(that: isA<DocumentWorkspaceStarted>())))
        .called(1);
  });

  testWidgets('shows viewer with loading indicator while opening', (
    tester,
  ) async {
    when(() => bloc.state)
        .thenReturn(const DocumentWorkspaceOpening(initialPageNumber: 1));
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    await pumpApp(tester, DocumentWorkspacePage(document: document));

    expect(find.text('Document Viewer'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('opens the document at the zoom from the settings', (
    tester,
  ) async {
    when(() => bloc.state)
        .thenReturn(const DocumentWorkspaceOpening(initialPageNumber: 3));
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    await pumpApp(tester, DocumentWorkspacePage(document: document));

    final config =
        verify(() => engine.buildViewer(config: captureAny(named: 'config')))
                .captured
                .single
            as DocumentEngineConfig;
    expect(config.openingZoom, OpeningZoom.wholePage);
    expect(config.initialPageNumber, 3);
  });

  testWidgets(
    'gives the viewer the typed password, and says when it was wrong',
    (tester) async {
      final l10n = AppLocalizationsEn();
      when(() => bloc.state)
          .thenReturn(const DocumentWorkspaceOpening(initialPageNumber: 1));
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

      await pumpApp(tester, DocumentWorkspacePage(document: document));
      final config =
          verify(() => engine.buildViewer(config: captureAny(named: 'config')))
                  .captured
                  .single
              as DocumentEngineConfig;

      // The page shows a spinner that never settles, so pump fixed times.
      Future<String?> answer(String password, {required bool isRetry}) async {
        final result = config.passwordProvider!();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(
          find.text(l10n.errorWrongPassword),
          isRetry ? findsOneWidget : findsNothing,
        );
        await tester.enterText(find.byType(TextField), password);
        await tester.tap(find.text(l10n.commonSubmit));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        return await result;
      }

      expect(await answer('wrong', isRetry: false), 'wrong');
      expect(await answer('12345678', isRetry: true), '12345678');
    },
  );

  testWidgets('shows why the document did not open, and tries again', (
    tester,
  ) async {
    when(() => bloc.state)
        .thenReturn(const DocumentWorkspaceError(CorruptDocumentFailure()));
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    await pumpApp(tester, DocumentWorkspacePage(document: document));
    clearInteractions(bloc);
    await tester.tap(find.text(AppLocalizationsEn().commonTryAgain));

    verify(() => bloc.add(any(that: isA<DocumentWorkspaceStarted>())))
        .called(1);
  });

  testWidgets('shows workspace view when loaded', (tester) async {
    when(() => bloc.state).thenReturn(
      const DocumentWorkspaceLoaded(
        currentPage: 1,
        pageCount: 10,
        currentZoom: 1,
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    await pumpApp(tester, DocumentWorkspacePage(document: document));

    expect(find.byType(DocumentWorkspaceView), findsOneWidget);
  });

  testWidgets('keeps the same actions when the state changes', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [
        DocumentWorkspaceLoaded(currentPage: 2, pageCount: 10, currentZoom: 1),
      ]),
      initialState: const DocumentWorkspaceLoaded(
        currentPage: 1,
        pageCount: 10,
        currentZoom: 1,
      ),
    );

    await pumpApp(tester, DocumentWorkspacePage(document: document));
    final before = tester.widget<DocumentWorkspaceView>(
      find.byType(DocumentWorkspaceView),
    );
    await tester.pump();
    final after = tester.widget<DocumentWorkspaceView>(
      find.byType(DocumentWorkspaceView),
    );

    expect(after.viewModel.currentPage, 2);
    expect(after.actions, same(before.actions));
    expect(after.documentViewer, same(before.documentViewer));
  });

  testWidgets('looks up each text selected with the dictionary tool once', (
    tester,
  ) async {
    const loaded = DocumentWorkspaceLoaded(
      currentPage: 1,
      pageCount: 10,
      currentZoom: 1,
    );
    final requested = loaded.copyWith(
      dictionaryLookupRequest: const DictionaryLookupRequest(
        id: 1,
        text: 'ledger',
      ),
    );
    whenListen(
      bloc,
      Stream.fromIterable([
        requested,
        // Another change must not repeat the lookup.
        requested.copyWith(currentPage: 2),
      ]),
      initialState: loaded,
    );

    await pumpApp(tester, DocumentWorkspacePage(document: document));
    await tester.pump();

    verify(() => dictionary.lookup('ledger')).called(1);
  });

  testWidgets('shows the state of the dictionary cubit', (tester) async {
    const found = DictionaryState(query: 'ledger');
    when(() => bloc.state).thenReturn(
      const DocumentWorkspaceLoaded(
        currentPage: 1,
        pageCount: 10,
        currentZoom: 1,
      ),
    );
    whenListen(
      dictionary,
      Stream.value(found),
      initialState: const DictionaryState(),
    );

    await pumpApp(tester, DocumentWorkspacePage(document: document));
    await tester.pump();

    final view = tester.widget<DocumentWorkspaceView>(
      find.byType(DocumentWorkspaceView),
    );
    expect(view.viewModel.dictionaryState, found);
  });

  testWidgets('creates its engine once across rebuilds', (tester) async {
    when(() => bloc.state).thenReturn(
      const DocumentWorkspaceLoaded(
        currentPage: 1,
        pageCount: 10,
        currentZoom: 1,
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());

    // A parent rebuild creates a new widget for the same page.
    await pumpApp(tester, DocumentWorkspacePage(document: document));
    await pumpApp(tester, DocumentWorkspacePage(document: document));

    verify(() => engineFactory.create(document)).called(1);
  });

  testWidgets('keeps the same viewer when the document finishes opening', (
    tester,
  ) async {
    _CountingViewer.mounts = 0;
    when(() => engine.buildViewer(config: any(named: 'config')))
        .thenReturn(const _CountingViewer());
    whenListen(
      bloc,
      Stream.fromIterable(const [
        DocumentWorkspaceLoaded(currentPage: 1, pageCount: 10, currentZoom: 1),
      ]),
      initialState: const DocumentWorkspaceOpening(initialPageNumber: 1),
    );

    await pumpApp(tester, DocumentWorkspacePage(document: document));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump();

    expect(find.byType(DocumentWorkspaceView), findsOneWidget);
    expect(find.byType(_CountingViewer), findsOneWidget);
    expect(_CountingViewer.mounts, 1);
    verify(() => engine.buildViewer(config: any(named: 'config'))).called(1);
    // The desktop layout is the one that shows the viewer.
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}

/// Stands in for the PDF viewer and counts how often it is mounted: a
/// remount reloads the document and detaches the engine's controller.
class _CountingViewer extends StatefulWidget {
  const _CountingViewer();

  static int mounts = 0;

  @override
  State<_CountingViewer> createState() => _CountingViewerState();
}

class _CountingViewerState extends State<_CountingViewer> {
  @override
  void initState() {
    super.initState();
    _CountingViewer.mounts++;
  }

  @override
  Widget build(BuildContext context) => const Text('Document Viewer');
}
