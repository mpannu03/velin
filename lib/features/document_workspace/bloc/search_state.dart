part of 'document_workspace_bloc.dart';

@immutable
class SearchState extends Equatable {
  const SearchState({
    this.query,
    this.results = const [],
    this.isLoading = false,
    this.currentIndex,
  });

  final String? query;
  final List<TextSearchResult> results;
  final bool isLoading;
  final int? currentIndex;

  SearchState copyWith({
    Object? query = unset,
    List<TextSearchResult>? results,
    bool? isLoading,
    Object? currentIndex = unset,
  }) {
    return SearchState(
      query: copyNullable(query, this.query),
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      currentIndex: copyNullable(currentIndex, this.currentIndex),
    );
  }

  @override
  List<Object?> get props => [query, results, isLoading, currentIndex];
}
