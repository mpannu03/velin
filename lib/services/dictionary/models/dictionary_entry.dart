import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:velin/services/dictionary/models/models.dart';

@immutable
class DictionaryEntry {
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
  bool operator ==(covariant DictionaryEntry other) {
    if (identical(this, other)) return true;

    return other.word == word && listEquals(other.languages, languages);
  }

  @override
  int get hashCode => word.hashCode ^ languages.hashCode;
}
