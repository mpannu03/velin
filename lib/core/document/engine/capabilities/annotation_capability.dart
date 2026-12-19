import 'package:equatable/equatable.dart';

abstract interface class AnnotationCapability {
  Future<List<Annotation>> get annotations;

  void goto(Annotation annotation);
}

class Annotation extends Equatable {
  const Annotation({
    required this.id,
    required this.pageNumber,
    this.title,
    this.subject,
    this.content,
    this.creationDate,
  });

  final String id;
  final String? title;
  final String? subject;
  final String? content;
  final String? creationDate;
  final int pageNumber;

  @override
  List<Object?> get props => [
    id,
    title,
    subject,
    content,
    creationDate,
    pageNumber,
  ];
}
