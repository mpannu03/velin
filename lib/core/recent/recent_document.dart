import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/document/document.dart';

@immutable
class RecentDocument extends Equatable {
  const RecentDocument({
    required this.path,
    required this.pageCount,
    required this.currentPage,
    required this.lastOpenedAt,
    required this.documentType,
  });

  final String path;
  final int pageCount;
  final int currentPage;
  final DateTime lastOpenedAt;
  final DocumentType documentType;

  @override
  List<Object?> get props => [
    path,
    pageCount,
    currentPage,
    lastOpenedAt,
    documentType,
  ];
}
