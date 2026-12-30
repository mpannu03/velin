import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:velin/app/commands/commands.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/engine/pdf/pdf_text_search_capability.dart';

import 'helpers/velin_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens a PDF, pages through it and zooms', (tester) async {
    final app = await startVelin(tester);
    final pdf = await app.createSamplePdf();

    // The same path as "Open with Velin" and drag-and-drop.
    await getIt<AppCommandHandler>().openPaths([pdf.path]);

    await pumpUntilFound(tester, find.byType(PdfViewer));
    await pumpUntilFound(tester, find.byTooltip(l10n.toolPageOf(1, 3)));

    // Toolbar navigation.
    await tester.tap(find.byTooltip(l10n.toolNextPage));
    await pumpUntilFound(tester, find.byTooltip(l10n.toolPageOf(2, 3)));

    // Mouse-wheel scrolling over the page moves on to the last one. pdfrx
    // scales wheel deltas down, so keep turning the wheel until it arrives.
    final viewerCenter = tester.getCenter(find.byType(PdfViewer));
    final lastPage = find.byTooltip(l10n.toolPageOf(3, 3));
    for (var tick = 0; tick < 60 && lastPage.evaluate().isEmpty; tick++) {
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: viewerCenter,
          scrollDelta: const Offset(0, 400),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await pumpUntilFound(tester, lastPage);

    // Zooming in raises the zoom shown in the toolbar.
    final controller = tester
        .widget<PdfViewer>(find.byType(PdfViewer))
        .controller!;
    final zoomBefore = controller.currentZoom;
    await tester.tap(find.byTooltip(l10n.toolZoomIn));
    await pumpUntil(
      tester,
      () => controller.currentZoom > zoomBefore,
      description: 'the zoom rises above $zoomBefore',
    );
  });

  testWidgets('searches a PDF and goes to a match', (tester) async {
    final app = await startVelin(tester);
    final pdf = app.createTextPdf(['Velin one', 'nothing', 'velin two']);

    await getIt<AppCommandHandler>().openPaths([pdf.path]);
    await pumpUntilFound(tester, find.byTooltip(l10n.toolPageOf(1, 3)));

    final controller = tester
        .widget<PdfViewer>(find.byType(PdfViewer))
        .controller!;
    final searcher = PdfTextSearcher(controller);
    addTearDown(searcher.dispose);
    final search = PdfTextSearchCapability(searcher);

    // The stream closes when the whole document has been searched.
    var results = const <TextSearchResult>[];
    var isDone = false;
    search
        .search('velin', true)
        .listen((found) => results = found, onDone: () => isDone = true);
    await pumpUntil(tester, () => isDone, description: 'the search is done');

    expect(results.map((result) => result.pageNumber), [1, 3]);

    unawaited(search.selectResult(results.last));
    await pumpUntilFound(tester, find.byTooltip(l10n.toolPageOf(3, 3)));
  });
}
