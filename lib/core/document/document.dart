import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:velin/core/document/document_type.dart';

export 'document_repository.dart';
export 'document_service.dart';
export 'document_type.dart';

@immutable
class Document {
  Document({required this.path, required this.type}) : id = const Uuid().v4();

  final String id;
  final String path;
  final DocumentType type;

  @override
  String toString() => 'Document(id: $id, path: $path, type: $type)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Document &&
        other.id == id &&
        other.path == path &&
        other.type == type;
  }

  @override
  int get hashCode => Object.hash(id, path, type);
}
