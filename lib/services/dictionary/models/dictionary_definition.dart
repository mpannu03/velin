import 'dart:convert';

import 'package:flutter/foundation.dart';

@immutable
class DictionaryDefinition {
  const DictionaryDefinition({
    required this.definition,
    required this.examples,
  });
  factory DictionaryDefinition.fromMap(Map<String, dynamic> map) {
    return DictionaryDefinition(
      definition: map['definition'] as String,
      examples:
          (map['examples'] as List?)?.whereType<String>().toList(
            growable: false,
          ) ??
          const [],
    );
  }

  factory DictionaryDefinition.fromJson(String source) =>
      DictionaryDefinition.fromMap(json.decode(source) as Map<String, dynamic>);

  final String definition;
  final List<String> examples;

  @override
  bool operator ==(covariant DictionaryDefinition other) {
    if (identical(this, other)) return true;

    return other.definition == definition &&
        listEquals(other.examples, examples);
  }

  @override
  int get hashCode => definition.hashCode ^ examples.hashCode;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'definition': definition, 'examples': examples};
  }

  String toJson() => json.encode(toMap());
}
