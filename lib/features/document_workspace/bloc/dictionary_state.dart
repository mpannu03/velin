part of 'document_workspace_bloc.dart';

@immutable
class DictionaryState extends Equatable {
  const DictionaryState({this.query, this.result, this.isLoading = false});

  final String? query;
  final DictionaryEntry? result;
  final bool isLoading;

  DictionaryState copyWith({Object? query, Object? result, bool? isLoading}) {
    return DictionaryState(
      query: copyNullable(query, this.query),
      result: copyNullable(result, this.result),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [query, result, isLoading];
}
