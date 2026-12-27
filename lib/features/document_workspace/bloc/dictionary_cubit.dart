import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/services/dictionary/dictionary.dart';
import 'package:velin/shared/effects/effects.dart';

/// Looks words up for the dictionary panel.
class DictionaryCubit extends Cubit<DictionaryState> {
  DictionaryCubit({
    required this._dictionaryService,
    required this._appEffectController,
  }) : super(const DictionaryState());

  final DictionaryService _dictionaryService;
  final AppEffectController _appEffectController;

  /// Counts lookups and clears, so a slow earlier lookup can never overwrite
  /// what came after it.
  int _latestRequest = 0;

  Future<void> lookup(String text) async {
    final word = text.trim();
    if (word.isEmpty) return;

    final request = ++_latestRequest;
    emit(DictionaryState(query: text, isLoading: true));

    final result = await _dictionaryService.lookup(word);

    if (isClosed || request != _latestRequest) return;

    switch (result) {
      case Success(:final data):
        emit(DictionaryState(query: text, result: data));
      case Failure(:final failure):
        emit(DictionaryState(query: text));
        _appEffectController.notifyFailure(failure);
    }
  }

  void clear() {
    _latestRequest++;
    emit(const DictionaryState(query: ''));
  }
}
