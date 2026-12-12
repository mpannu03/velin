import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/features/reader/reader.dart';

void main() {
  group('ReaderViewModel.fromState', () {
    final document = Document(path: '/a.pdf', type: DocumentType.pdf);

    test('copies the documents and the selected one from the state', () {
      final state = ReaderLoaded(
        documents: [document],
        selectedDocument: document,
      );

      expect(
        ReaderViewModel.fromState(state),
        ReaderViewModel(documents: [document], selectedDocument: document),
      );
    });

    test('equal states give equal view models', () {
      expect(
        ReaderViewModel.fromState(ReaderLoaded(documents: [document])),
        ReaderViewModel.fromState(ReaderLoaded(documents: [document])),
      );
    });
  });
}
