part of 'document_workspace_bloc.dart';

@immutable
class DictionaryState extends Equatable {
  const DictionaryState({this.query, this.result, this.isLoading = false});

  final String? query;
  final DictionaryEntry? result;
  final bool isLoading;

  DictionaryState copyWith({Object? query, Object? result, bool? isLoading}) {
    return DictionaryState(
      query: identical(query, _unset) ? this.query : query as String?,
      result: identical(result, _unset)
          ? this.result
          : result as DictionaryEntry?,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [query, result, isLoading];
}
