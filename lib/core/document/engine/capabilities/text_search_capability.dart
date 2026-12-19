import 'package:equatable/equatable.dart';

abstract interface class TextSearchCapability {
  Stream<List<TextSearchResult>> search(String text, bool caseInsensitive);

  Future<void> clear();

  Future<void> selectResult(TextSearchResult result);
}

class TextSearchResult extends Equatable {
  const TextSearchResult({
    required this.index,
    required this.pageNumber,
    required this.text,
  });

  final int index;
  final int pageNumber;
  final String text;

  @override
  List<Object?> get props => [index, pageNumber, text];
}
