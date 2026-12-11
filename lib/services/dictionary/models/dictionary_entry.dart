import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/services/dictionary/models/models.dart';

@immutable
class DictionaryEntry extends Equatable {
  const DictionaryEntry({required this.word, required this.languages});
  factory DictionaryEntry.fromMap(Map<String, dynamic> map) {
    return DictionaryEntry(
      word: map['word'] as String,
      languages: (map['languages'] as List)
          .map((x) => DictionaryLanguage.fromMap(x as Map<String, dynamic>))
          .toList(),
    );
  }

  factory DictionaryEntry.fromJson(String source) =>
      DictionaryEntry.fromMap(json.decode(source) as Map<String, dynamic>);

  final String word;
  final List<DictionaryLanguage> languages;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'word': word,
      'languages': languages.map((x) => x.toMap()).toList(),
    };
  }

  String toJson() => json.encode(toMap());

  @override
  String toString() => 'DictionaryEntry(word: $word, languages: $languages)';

  @override
  List<Object?> get props => [word, languages];
}
