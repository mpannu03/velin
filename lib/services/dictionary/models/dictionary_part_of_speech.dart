import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/services/dictionary/models/models.dart';

@immutable
class DictionaryPartOfSpeech extends Equatable {
  const DictionaryPartOfSpeech({required this.name, required this.definitions});

  factory DictionaryPartOfSpeech.fromMap(Map<String, dynamic> map) {
    return DictionaryPartOfSpeech(
      name: map['name'] as String,
      definitions: (map['definitions'] as List)
          .map((x) => DictionaryDefinition.fromMap(x as Map<String, dynamic>))
          .toList(),
    );
  }

  factory DictionaryPartOfSpeech.fromJson(String source) =>
      DictionaryPartOfSpeech.fromMap(
        json.decode(source) as Map<String, dynamic>,
      );

  /// e.g. `Noun`, `Verb`, `Adjective`.
  final String name;

  final List<DictionaryDefinition> definitions;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'definitions': definitions.map((x) => x.toMap()).toList(),
    };
  }

  String toJson() => json.encode(toMap());

  @override
  String toString() =>
      'DictionaryPartOfSpeech(name: $name, definitions: $definitions)';

  @override
  List<Object?> get props => [name, definitions];
}
