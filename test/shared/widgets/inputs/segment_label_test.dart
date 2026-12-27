import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/widgets/widgets.dart';

import '../../../helpers/helpers.dart';

void main() {
  testWidgets('SegmentLabel shrinks to one line where it does not fit', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: SizedBox(width: 60, child: SegmentLabel('Everything at once')),
      ),
    );

    final label = tester.getRect(find.byType(SegmentLabel));
    final text = tester.getRect(find.byType(Text));
    expect(text.width, lessThanOrEqualTo(label.width));
  });
}
