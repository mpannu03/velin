import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/engine/engine.dart';

void main() {
  Future<void> pumpThumb(WidgetTester tester, {required Size size}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox.fromSize(
            size: size,
            child: PdfScrollThumb(size: size),
          ),
        ),
      ),
    );
  }

  BoxDecoration decorationOf(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(PdfScrollThumb),
        matching: find.byType(DecoratedBox),
      ),
    );
    return box.decoration as BoxDecoration;
  }

  testWidgets('draws a muted pill rounded by its thickness', (tester) async {
    await pumpThumb(tester, size: const Size(12, 56));

    final context = tester.element(find.byType(PdfScrollThumb));
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final decoration = decorationOf(tester);
    expect(decoration.color, muted.withValues(alpha: 0.6));
    expect(decoration.borderRadius, BorderRadius.circular(12));
  });

  testWidgets('rounds a horizontal thumb by its height', (tester) async {
    await pumpThumb(tester, size: const Size(56, 12));

    expect(decorationOf(tester).borderRadius, BorderRadius.circular(12));
  });

  testWidgets('shows a grab cursor', (tester) async {
    await pumpThumb(tester, size: const Size(12, 56));

    final region = tester.widget<MouseRegion>(
      find.descendant(
        of: find.byType(PdfScrollThumb),
        matching: find.byType(MouseRegion),
      ),
    );
    expect(region.cursor, SystemMouseCursors.grab);
  });
}
