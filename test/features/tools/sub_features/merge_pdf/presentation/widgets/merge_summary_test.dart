import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../../../../helpers/helpers.dart';

void main() {
  const a = MergePdfToolInput(filePath: '/a.pdf', pageCount: 3);
  const b = MergePdfToolInput(filePath: '/b.pdf');

  group('MergeSummary', () {
    testWidgets('counts the pages of the result', (tester) async {
      await pumpApp(tester, const MergeSummary(inputs: [a, a], totalPages: 6));

      expect(find.text('6'), findsOneWidget);
      expect(find.text('pages from 2 files'), findsOneWidget);
    });

    testWidgets('counts files while some pages are not known', (tester) async {
      await pumpApp(
        tester,
        const MergeSummary(inputs: [a, b], totalPages: null),
      );

      expect(find.text('2'), findsOneWidget);
      expect(find.text('files'), findsOneWidget);
    });
  });
}
