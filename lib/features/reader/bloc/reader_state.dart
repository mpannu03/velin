part of 'reader_bloc.dart';

sealed class ReaderState {
  const ReaderState();
}

final class ReaderInitial extends ReaderState {
  const ReaderInitial();
}

final class ReaderLoading extends ReaderState {
  const ReaderLoading();
}

final class ReaderLoaded extends ReaderState {
  const ReaderLoaded({required this.documents, this.selectedDocument});

  factory ReaderLoaded.empty() => const ReaderLoaded(documents: []);

  final List<Document> documents;
  final Document? selectedDocument;

  ReaderLoaded copyWith({
    List<Document>? documents,
    Object? selectedDocument = unset,
  }) {
    return ReaderLoaded(
      documents: documents ?? this.documents,
      selectedDocument: copyNullable(selectedDocument, this.selectedDocument),
    );
  }
}

final class ReaderError extends ReaderState {
  const ReaderError(this.failure);

  final AppFailure failure;
}
