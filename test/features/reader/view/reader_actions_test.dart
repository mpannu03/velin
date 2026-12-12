import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/features/reader/reader.dart';

class MockReaderBloc extends MockBloc<ReaderEvent, ReaderState>
    implements ReaderBloc;

void main() {
  setUpAll(() => registerFallbackValue(const ReaderStarted()));

  group('ReaderActions.of', () {
    test('sends every action to the bloc as an event', () {
      final bloc = MockReaderBloc();
      final document = Document(path: '/a.pdf', type: DocumentType.pdf);

      ReaderActions.of(bloc)
        ..onOpenDocument()
        ..onDocumentSelected(document)
        ..onDocumentClosed(document);

      verify(() => bloc.add(const ReaderDocumentOpened())).called(1);
      verify(
        () => bloc.add(
          any(
            that: isA<ReaderDocumentSelected>().having(
              (event) => event.document,
              'document',
              document,
            ),
          ),
        ),
      ).called(1);
      verify(
        () => bloc.add(
          any(
            that: isA<ReaderDocumentClosed>().having(
              (event) => event.document,
              'document',
              document,
            ),
          ),
        ),
      ).called(1);
    });
  });
}
