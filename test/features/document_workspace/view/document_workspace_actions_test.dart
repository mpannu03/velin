import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

class MockDocumentWorkspaceBloc
    extends MockBloc<DocumentWorkspaceEvent, DocumentWorkspaceState>
    implements DocumentWorkspaceBloc;

class MockDocumentEngineActions extends Mock implements DocumentEngineActions;

void main() {
  late MockDocumentWorkspaceBloc bloc;
  late MockDocumentEngineActions engine;
  late DocumentWorkspaceActions actions;

  setUpAll(() => registerFallbackValue(const DocumentWorkspaceStarted()));

  setUp(() {
    bloc = MockDocumentWorkspaceBloc();
    engine = MockDocumentEngineActions();
    when(engine.zoomIn).thenAnswer((_) async {});
    when(engine.zoomOut).thenAnswer((_) async {});
    when(engine.fitWidth).thenAnswer((_) async {});
    when(engine.fitPage).thenAnswer((_) async {});
    when(engine.previousPage).thenAnswer((_) async {});
    when(engine.nextPage).thenAnswer((_) async {});
    when(() => engine.goToPage(any())).thenAnswer((_) async {});

    actions = DocumentWorkspaceActions.of(bloc, engine);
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

    test('sends everything else to the bloc as events', () {
      const result = TextSearchResult(index: 0, pageNumber: 1, text: 'velin');
      final bookmark = Bookmark(id: 'b1', title: 'Intro', page: 1);
      const annotation = Annotation(id: 'a1', pageNumber: 1);

      actions
        ..onToolSelected(WorkspaceTool.dictionary)
        ..onPanelSelected(WorkspacePanel.search)
        ..onPanelClosed()
        ..onTextSearch('velin', true)
        ..onClearSearch()
        ..onTextSearchResultSelected(result)
        ..onBookmarkSelected(bookmark)
        ..onAnnotationSelected(annotation)
        ..onDictionaryLookup('word')
        ..onClearDictionary();

      final events = verify(() => bloc.add(captureAny())).captured;
      expect(events, [
        isA<DocumentWorkspaceToolSelected>(),
        isA<DocumentWorkspacePanelSelected>(),
        isA<DocumentWorkspacePanelClosed>(),
        isA<DocumentWorkspaceSearch>(),
        isA<DocumentWorkspaceClearSearch>(),
        isA<DocumentWorkspaceSelectSearch>(),
        isA<DocumentWorkspaceSelectBookmark>(),
        isA<DocumentWorkspaceSelectAnnotation>(),
        isA<DocumentWorkspaceDictionaryLookup>(),
        isA<DocumentWorkspaceClearDictionary>(),
      ]);
    });
  });
}
