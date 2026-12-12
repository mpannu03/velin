import 'package:equatable/equatable.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/features/reader/bloc/bloc.dart';

/// What the reader shows: the open documents and the selected one.
class ReaderViewModel extends Equatable {
  const ReaderViewModel({required this.documents, this.selectedDocument});

  /// The view model of a loaded reader [state].
  factory ReaderViewModel.fromState(ReaderLoaded state) {
    return ReaderViewModel(
      documents: state.documents,
      selectedDocument: state.selectedDocument,
    );
  }

  final List<Document> documents;
  final Document? selectedDocument;

  @override
  List<Object?> get props => [documents, selectedDocument];
}
