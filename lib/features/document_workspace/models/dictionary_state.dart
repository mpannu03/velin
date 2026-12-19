import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:velin/core/copy_with/copy_with.dart';
import 'package:velin/services/dictionary/dictionary.dart';

@immutable
class DictionaryState extends Equatable {
  const DictionaryState({this.query, this.result, this.isLoading = false});

  final String? query;
  final DictionaryEntry? result;
  final bool isLoading;

  DictionaryState copyWith({
    Object? query = unset,
    Object? result = unset,
    bool? isLoading,
  }) {
    return DictionaryState(
      query: copyNullable(query, this.query),
      result: copyNullable(result, this.result),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [query, result, isLoading];
}
