import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/app/navigation/app_navigation.dart';
import 'package:velin/app/navigation/desktop_navigation.dart';
import 'package:velin/app/shell/desktop_shell.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/features/reader/reader.dart';

import '../../helpers/golden.dart';

Document _document(String name) =>
    Document(path: '/home/ada/Documents/$name.pdf', type: DocumentType.pdf);

final List<Document> _documents = [
  _document('Pride and Prejudice'),
  _document('Quarterly report for the board, third revision'),
  _document('Lease agreement'),
];

final List<RecentDocument> _recents = [
  for (final (index, document) in _documents.indexed)
    RecentDocument(
      path: document.path,
      pageCount: 40,
      currentPage: 12 * (index + 1),
      // Old enough to show as a fixed date, not "days ago".
      lastOpenedAt: DateTime(2025, 3, 14 - index),
      documentType: document.type,
    ),
];

final _homeActions = HomeActions(
  onRecentDocumentSelected: (_) {},
  onOpenDocument: () {},
  onBrowseTools: () {},
  onToolSelected: (_) {},
  thumbnailLoader: (_) async => null,
);

Widget _shell({
  required AppNavigationItem section,
  required List<Document> documents,
  Document? selected,
}) {
  return DesktopShell(
    tabs: ReaderDocumentTabs(
      documents: documents,
      selectedDocument: selected,
      onDocumentSelected: (_) {},
      onDocumentClosed: (_) {},
      onOpenDocument: () {},
    ),
    navigation: DesktopNavigation(
      selectedItem: section,
      onItemSelected: (_) {},
    ),
    child: section == AppNavigationItem.home
        ? HomeView(
            viewModel: HomeViewModel(recentDocuments: _recents),
            actions: _homeActions,
          )
        : const SizedBox.expand(),
  );
}

void main() {
  setUp(() {
    // The window controls ask the window whether it is maximized.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('window_manager'),
          (_) async => false,
        );
  });

  viewGoldenTest(
    'window frame on Home',
    fileName: 'desktop_shell_home',
    builder: () =>
        _shell(section: AppNavigationItem.home, documents: _documents),
  );

  viewGoldenTest(
    'window frame while reading',
    fileName: 'desktop_shell_reader',
    builder: () => _shell(
      section: AppNavigationItem.reader,
      documents: _documents,
      selected: _documents[1],
    ),
  );

  viewGoldenTest(
    'window frame with more tabs than fit',
    fileName: 'desktop_shell_many_tabs',
    size: const Size(720, 480),
    builder: () {
      final documents = [
        for (var i = 1; i <= 9; i++) _document('Chapter $i draft'),
      ];
      return _shell(
        section: AppNavigationItem.reader,
        documents: documents,
        selected: documents.last,
      );
    },
  );
}
