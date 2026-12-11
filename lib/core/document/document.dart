import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:velin/core/document/document_type.dart';

export 'document_repository.dart';
export 'document_service.dart';
export 'document_type.dart';

@immutable
class Document extends Equatable {
  Document({required this.path, required this.type}) : id = const Uuid().v4();

  final String id;
  final String path;
  final DocumentType type;

  @override
  String toString() => 'Document(id: $id, path: $path, type: $type)';

  @override
  List<Object?> get props => [id, path, type];
}
