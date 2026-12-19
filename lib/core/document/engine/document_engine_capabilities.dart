import 'package:equatable/equatable.dart';

class DocumentEngineCapabilities extends Equatable {
  const DocumentEngineCapabilities({
    this.textSelection = false,
    this.search = false,
    this.comments = false,
    this.bookmarks = false,
  });

  final bool textSelection;
  final bool search;
  final bool comments;
  final bool bookmarks;

  @override
  List<Object?> get props => [textSelection, search, comments, bookmarks];
}
