import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/features/reader/bloc/bloc.dart';

/// What the user can do in the reader.
class ReaderActions {
  const ReaderActions({
    required this.onOpenDocument,
    required this.onDocumentSelected,
    required this.onDocumentClosed,
  });

  /// The actions that send their events to [bloc].
  factory ReaderActions.of(ReaderBloc bloc) {
    return ReaderActions(
      onOpenDocument: () => bloc.add(const ReaderDocumentOpened()),
      onDocumentSelected: (document) {
        bloc.add(ReaderDocumentSelected(document));
      },
      onDocumentClosed: (document) => bloc.add(ReaderDocumentClosed(document)),
    );
  }

  final VoidCallback onOpenDocument;
  final ValueChanged<Document> onDocumentSelected;
  final ValueChanged<Document> onDocumentClosed;
}
