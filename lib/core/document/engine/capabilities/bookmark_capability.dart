import 'package:equatable/equatable.dart';

abstract interface class BookmarkCapability {
  Future<List<Bookmark>> get bookmarks;

  void goto(Bookmark bookmark);
}

class Bookmark extends Equatable {
  const Bookmark({
    required this.id,
    required this.title,
    required this.page,
    this.children = const [],
  });

  final String id;
  final String title;
  final int page;
  final List<Bookmark> children;

  @override
  List<Object?> get props => [id, title, page, children];
}
