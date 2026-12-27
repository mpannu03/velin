import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/document_type.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/home.dart';

import '../../../helpers/golden.dart';

/// Older than five weeks, so the screen shows a fixed date rather than a
/// "days ago" that would change the golden every day.
final _openedAt = DateTime(2025, 3, 14, 9, 30);

final _documents = [
  RecentDocument(
    path: '/home/ada/Documents/Quarterly report.pdf',
    pageCount: 42,
    currentPage: 12,
    lastOpenedAt: _openedAt,
    documentType: DocumentType.pdf,
  ),
  RecentDocument(
    path: '/home/ada/Documents/Contracts/Lease agreement.pdf',
    pageCount: 8,
    currentPage: 8,
    lastOpenedAt: _openedAt.subtract(const Duration(days: 3)),
    documentType: DocumentType.pdf,
  ),
  RecentDocument(
    path: '/home/ada/Downloads/Flutter cookbook.pdf',
    pageCount: 310,
    currentPage: 1,
    lastOpenedAt: _openedAt.subtract(const Duration(days: 20)),
    documentType: DocumentType.pdf,
  ),
  RecentDocument(
    path: '/home/ada/Books/Pride and Prejudice.pdf',
    pageCount: 479,
    currentPage: 112,
    lastOpenedAt: _openedAt.add(const Duration(days: 1)),
    documentType: DocumentType.pdf,
  ),
];

final _actions = HomeActions(
  onRecentDocumentSelected: (_) {},
  onOpenDocument: () {},
  onBrowseTools: () {},
  onToolSelected: (_) {},
  thumbnailLoader: (_) async => null,
);

void main() {
  viewGoldenTest(
    'home without recent documents',
    fileName: 'home_empty',
    builder: () => HomeView(
      viewModel: const HomeViewModel(recentDocuments: []),
      actions: _actions,
    ),
  );

  viewGoldenTest(
    'home with recent documents',
    fileName: 'home_recent',
    builder: () => HomeView(
      viewModel: HomeViewModel(recentDocuments: _documents),
      actions: _actions,
    ),
  );

  // The page next to the side rail in the smallest window (720px wide).
  viewGoldenTest(
    'home in a small window',
    fileName: 'home_small',
    size: const Size(656, 800),
    builder: () => HomeView(
      viewModel: HomeViewModel(recentDocuments: _documents),
      actions: _actions,
    ),
  );
}
