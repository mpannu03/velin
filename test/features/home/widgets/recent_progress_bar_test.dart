import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/home/widgets/recent_progress_bar.dart';

import '../../../helpers/helpers.dart';

void main() {
  group('RecentProgressBar', () {
    Future<double> strokeWidth(WidgetTester tester, double value) async {
      await pumpApp(
        tester,
        Center(
          child: SizedBox(width: 200, child: RecentProgressBar(value: value)),
        ),
      );
      return tester
          .getSize(
            find.descendant(
              of: find.byType(RecentProgressBar),
              matching: find.byType(DecoratedBox),
            ),
          )
          .width;
    }

    testWidgets('is as long as the part that was read', (tester) async {
      expect(await strokeWidth(tester, 0.5), 100);
      expect(await strokeWidth(tester, 3), 200);
    });

    testWidgets('keeps room for its end line on the first pages', (
      tester,
    ) async {
      expect(await strokeWidth(tester, 0), greaterThan(2));
    });
  });
}
