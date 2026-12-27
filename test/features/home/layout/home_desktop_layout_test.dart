import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../helpers/helpers.dart';

void main() {
  final recents = [
    RecentDocument(
      path: '/docs/older.pdf',
      pageCount: 10,
      currentPage: 10,
      lastOpenedAt: DateTime(2026),
      documentType: DocumentType.pdf,
    ),
    RecentDocument(
      path: '/docs/latest.pdf',
      pageCount: 40,
      currentPage: 10,
      lastOpenedAt: DateTime(2026, 2),
      documentType: DocumentType.pdf,
    ),
  ];

  late int openRequests;
  late List<RecentDocument> resumed;
  late List<ToolDefinition> toolsSelected;

  setUp(() {
    openRequests = 0;
    resumed = [];
    toolsSelected = [];
  });

  Future<void> pumpLayout(
    WidgetTester tester, {
    required List<RecentDocument> documents,
    Size size = const Size(1400, 1000),
  }) async {
    await setViewSize(tester, size);
    addTearDown(() => resetViewSize(tester));

    await pumpApp(
      tester,
      HomeDesktopLayout(
        viewModel: HomeViewModel(recentDocuments: documents),
        actions: HomeActions(
          onRecentDocumentSelected: resumed.add,
          onOpenDocument: () => openRequests++,
          onBrowseTools: () {},
          onToolSelected: toolsSelected.add,
          thumbnailLoader: (_) async => null,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('without recents: an invitation with one Open button', (
    tester,
  ) async {
    await pumpLayout(tester, documents: const []);

    expect(find.text('Open your first document'), findsOneWidget);
    expect(find.text(testL10n.homeOpenDocument), findsOneWidget);
    expect(find.byType(CurrentDocument), findsNothing);
    expect(find.text('All documents'), findsNothing);

    await tester.tap(find.text(testL10n.homeOpenDocument));
    expect(openRequests, 1);
  });

  testWidgets('with recents: covers, one Open button and the table', (
    tester,
  ) async {
    await pumpLayout(tester, documents: recents);

    expect(find.byType(CurrentDocument), findsOneWidget);
    expect(find.text(testL10n.homeOpenDocument), findsOneWidget);
    expect(find.text('All documents'), findsOneWidget);
    // Each document appears on a cover and in the table.
    expect(find.text('latest'), findsNWidgets(2));
    expect(find.text('older'), findsNWidgets(2));
  });

  testWidgets('covers start with the most recently opened document', (
    tester,
  ) async {
    await pumpLayout(tester, documents: recents);

    await tester.tap(find.byType(RecentCover).first);

    expect(resumed, [recents.last]);
  });

  testWidgets('clicking a table row opens that document', (tester) async {
    await pumpLayout(tester, documents: recents);

    await tester.tap(find.text('older').last);

    expect(resumed, [recents.first]);
  });

  testWidgets('the Progress heading sorts the table by progress', (
    tester,
  ) async {
    await pumpLayout(tester, documents: recents);

    await tester.tap(find.text('Progress'));
    await tester.pump();

    // older is finished, latest a quarter read.
    final latestY = tester.getTopLeft(find.text('latest').last).dy;
    final olderY = tester.getTopLeft(find.text('older').last).dy;
    expect(olderY, lessThan(latestY));
  });

  testWidgets('search without matches says so', (tester) async {
    await pumpLayout(tester, documents: recents);

    await tester.enterText(find.byType(TextField), 'nothing-like-this');
    await tester.pump();

    expect(find.text('No matches for "nothing-like-this".'), findsOneWidget);
  });

  testWidgets('goes on with the most recent document', (tester) async {
    await pumpLayout(tester, documents: recents);

    expect(find.text(testL10n.homeStoppedAt(10, 40)), findsOneWidget);
    await tester.tap(find.text(testL10n.homeKeepReading));

    expect(resumed, [recents.last]);
  });

  testWidgets('a finished document can be opened again', (tester) async {
    await pumpLayout(tester, documents: [recents.first]);

    expect(find.text(testL10n.homeFinishedAll(10)), findsOneWidget);
    await tester.tap(find.text(testL10n.homeOpenAgain));

    expect(resumed, [recents.first]);
  });

  for (final (name, documents, size) in [
    ('with recents', recents, const Size(1400, 1000)),
    ('before anything was opened', <RecentDocument>[], const Size(1400, 1000)),
    ('in a narrow window', recents, const Size(700, 1600)),
  ]) {
    testWidgets('the common tools are there $name', (tester) async {
      await pumpLayout(tester, documents: documents, size: size);

      await tester.tap(find.text(testL10n.toolsCompressPdf));

      expect(toolsSelected, [ToolRegistry.compressPdf]);
    });
  }
}
