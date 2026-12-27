import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../../../../helpers/fake_page_previews.dart';
import '../../../../../../helpers/helpers.dart';

void main() {
  const first = MergePdfToolInput(filePath: '/docs/first.pdf', pageCount: 3);
  const second = MergePdfToolInput(filePath: '/docs/second.pdf', pageCount: 2);

  late List<Object> calls;

  setUp(() => calls = []);

  Future<void> pumpList(
    WidgetTester tester,
    List<MergePdfToolInput> inputs,
  ) async {
    await setViewSize(tester, const Size(1000, 900));
    addTearDown(() => resetViewSize(tester));
    await pumpApp(
      tester,
      PagePreviewScope(
        renderer: FakePagePreviews(const {
          '/docs/first.pdf': 3,
          '/docs/second.pdf': 2,
        }),
        child: SingleChildScrollView(
          child: MergeFileList(
            inputs: inputs,
            actions: MergePdfActions(
              task: ToolTaskHandle(),
              onBack: () {},
              onAddFiles: () {},
              onRemoveFile: (index) => calls.add(('remove', index)),
              onReorder: (from, to) => calls.add(('move', from, to)),
              onPageSelectionChanged: (index, text) =>
                  calls.add(('pages', index, text)),
              onPageToggled: (index, page) =>
                  calls.add(('toggle', index, page)),
              onPagesCounted: (path, count) =>
                  calls.add(('counted', path, count)),
              onOutputFileNameChanged: (_) {},
              onChooseOutputFolder: () {},
              onMerge: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('MergeFileList', () {
    testWidgets('reports how many pages each file has', (tester) async {
      await pumpList(tester, const [first, second]);

      expect(calls, [
        ('counted', '/docs/first.pdf', 3),
        ('counted', '/docs/second.pdf', 2),
      ]);
    });

    testWidgets('moves files with the arrows, except past the ends', (
      tester,
    ) async {
      await pumpList(tester, const [first, second]);
      calls.clear();

      final up = find.byTooltip(testL10n.toolsMoveFileUp);
      final down = find.byTooltip(testL10n.toolsMoveFileDown);
      for (final button in [up.first, down.first, up.last, down.last]) {
        await tester.tap(button);
      }

      expect(calls, [('move', 0, 1), ('move', 1, 0)]);
    });

    testWidgets('removes the file whose button is clicked', (tester) async {
      await pumpList(tester, const [first, second]);
      calls.clear();

      await tester.tap(find.byTooltip(testL10n.toolsRemoveFile).last);

      expect(calls, [('remove', 1)]);
    });

    testWidgets('clicking a page or typing pages names the file', (
      tester,
    ) async {
      await pumpList(tester, const [first, second]);
      calls.clear();

      await tester.tap(find.bySemanticsLabel('Page 2').last);
      await tester.enterText(find.byType(TextField).first, '1-2');

      expect(calls, [('toggle', 1, 2), ('pages', 0, '1-2')]);
    });

    testWidgets('says how many pages are kept, and when they make no sense', (
      tester,
    ) async {
      await pumpList(tester, [
        first.withSelectionText('1, 3'),
        second.withSelectionText('8'),
      ]);

      expect(find.text(testL10n.toolsMergePagesOf(2, 3)), findsOneWidget);
      expect(find.text(testL10n.toolsMergeCheckPages), findsOneWidget);
    });

    testWidgets('accepts the same file twice', (tester) async {
      await pumpList(tester, const [first, first]);

      expect(find.byType(MergeFileCard), findsNWidgets(2));
    });

    testWidgets('a file without a preview still has its pages field', (
      tester,
    ) async {
      await pumpList(tester, const [
        MergePdfToolInput(filePath: '/docs/locked.pdf'),
      ]);

      expect(find.text(testL10n.toolsPreviewUnavailable), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(calls, isEmpty);
    });
  });
}
