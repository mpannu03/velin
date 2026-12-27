import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/features/tools/tools.dart';

class MockDocumentWorkspaceBloc
    extends MockBloc<DocumentWorkspaceEvent, DocumentWorkspaceState>
    implements DocumentWorkspaceBloc;

class MockDictionaryCubit extends MockCubit<DictionaryState>
    implements DictionaryCubit;

class MockDocumentEngineActions extends Mock implements DocumentEngineActions;

void main() {
  late MockDocumentWorkspaceBloc bloc;
  late MockDictionaryCubit dictionary;
  late MockDocumentEngineActions engine;
  late List<String> locations;
  late DocumentWorkspaceActions actions;

  setUpAll(() => registerFallbackValue(const DocumentWorkspaceStarted()));

  setUp(() {
    locations = [];
    bloc = MockDocumentWorkspaceBloc();
    dictionary = MockDictionaryCubit();
    when(() => dictionary.lookup(any())).thenAnswer((_) async {});
    engine = MockDocumentEngineActions();
    when(engine.zoomIn).thenAnswer((_) async {});
    when(engine.zoomOut).thenAnswer((_) async {});
    when(engine.fitWidth).thenAnswer((_) async {});
    when(engine.fitPage).thenAnswer((_) async {});
    when(engine.previousPage).thenAnswer((_) async {});
    when(engine.nextPage).thenAnswer((_) async {});
    when(() => engine.goToPage(any())).thenAnswer((_) async {});

    actions = DocumentWorkspaceActions.of(
      bloc,
      dictionary,
      engine,
      navigate: locations.add,
      filePath: '/docs/open.pdf',
    );
  });

  group('DocumentWorkspaceActions.of', () {
    test('moves the view with the engine', () {
      actions
        ..zoomIn()
        ..zoomOut()
        ..fitWidth()
        ..fitPage()
        ..previousPage()
        ..nextPage()
        ..onGotoPage(4);

      verify(engine.zoomIn).called(1);
      verify(engine.zoomOut).called(1);
      verify(engine.fitWidth).called(1);
      verify(engine.fitPage).called(1);
      verify(engine.previousPage).called(1);
      verify(engine.nextPage).called(1);
      verify(() => engine.goToPage(4)).called(1);
    });

    test('looks words up with the dictionary cubit', () {
      actions
        ..onDictionaryLookup('word')
        ..onClearDictionary();

      verify(() => dictionary.lookup('word')).called(1);
      verify(dictionary.clear).called(1);
      verifyNever(() => bloc.add(any()));
    });

    test('opens a tool with the document', () {
      actions.onToolSelected(ToolRegistry.mergePdf);

      expect(locations, [ToolRegistry.mergePdf.routeFor('/docs/open.pdf')]);
      verifyNever(() => bloc.add(any()));
    });

    test('sends everything else to the bloc as events', () {
      const result = TextSearchResult(index: 0, pageNumber: 1, text: 'velin');
      const bookmark = Bookmark(id: 'b1', title: 'Intro', page: 1);
      const annotation = Annotation(id: 'a1', pageNumber: 1);

      actions
        ..onPanelSelected(WorkspacePanel.search)
        ..onPanelClosed()
        ..onTextSearch('velin', true)
        ..onClearSearch()
        ..onTextSearchResultSelected(result)
        ..onBookmarkSelected(bookmark)
        ..onAnnotationSelected(annotation);

      final events = verify(() => bloc.add(captureAny())).captured;
      expect(events, [
        isA<DocumentWorkspacePanelSelected>(),
        isA<DocumentWorkspacePanelClosed>(),
        isA<DocumentWorkspaceSearch>(),
        isA<DocumentWorkspaceClearSearch>(),
        isA<DocumentWorkspaceSelectSearch>(),
        isA<DocumentWorkspaceSelectBookmark>(),
        isA<DocumentWorkspaceSelectAnnotation>(),
      ]);
    });
  });
}
