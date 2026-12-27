import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/widgets/panel/search_result_item.dart';
import 'package:velin/shared/theme/theme.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('SearchResultItem', () {
    Future<List<String>> markedText(WidgetTester tester, String query) async {
      await pumpApp(
        tester,
        SearchResultItem(
          result: const TextSearchResult(
            index: 0,
            pageNumber: 12,
            text: 'Pride (and) pride',
          ),
          query: query,
          onTap: () {},
        ),
      );
      final marked = <String>[];
      for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
        text.text.visitChildren((span) {
          if (span is TextSpan &&
              span.style?.backgroundColor == AppPalette.light.marker) {
            marked.add(span.text!);
          }
          return true;
        });
      }
      return marked;
    }

    testWidgets('marks every match, whatever its case', (tester) async {
      expect(await markedText(tester, 'pride'), ['Pride', 'pride']);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('takes the query as plain text, not a pattern', (tester) async {
      expect(await markedText(tester, '(and)'), ['(and)']);
      expect(await markedText(tester, '.'), isEmpty);
      expect(await markedText(tester, ''), isEmpty);
    });
  });
}
