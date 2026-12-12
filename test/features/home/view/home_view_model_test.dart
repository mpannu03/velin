import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/home.dart';

void main() {
  group('HomeViewModel.fromState', () {
    final recent = RecentDocument(
      path: '/a.pdf',
      pageCount: 3,
      currentPage: 1,
      lastOpenedAt: DateTime(2026),
      documentType: DocumentType.pdf,
    );

    test('copies the recent documents and the opening flag', () {
      expect(
        HomeViewModel.fromState(
          HomeState(recentDocuments: [recent], isOpening: true, openToken: 2),
        ),
        HomeViewModel(recentDocuments: [recent], isOpening: true),
      );
    });

    test('ignores the open token, so opening does not rebuild the view', () {
      expect(
        HomeViewModel.fromState(const HomeState(openToken: 1)),
        HomeViewModel.fromState(const HomeState(openToken: 2)),
      );
    });
  });
}
