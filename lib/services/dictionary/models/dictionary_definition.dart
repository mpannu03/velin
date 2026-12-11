import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
class DictionaryDefinition extends Equatable {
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

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'definition': definition, 'examples': examples};
  }

  String toJson() => json.encode(toMap());

  @override
  List<Object?> get props => [definition, examples];
}
