import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/l10n/app_localizations_en.dart';
import 'package:velin/shared/widgets/widgets.dart';

import '../../../helpers/helpers.dart';

void main() {
  final l10n = AppLocalizationsEn();

  /// Opens the dialog; the returned list gets its result once it closes.
  Future<List<String?>> open(
    WidgetTester tester, {
    bool isRetry = false,
  }) async {
    final results = <String?>[];
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await showPasswordDialog(context: context, isRetry: isRetry),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('returns the typed password on submit', (tester) async {
    final results = await open(tester);

    await tester.enterText(find.byType(TextField), '12345678');
    await tester.tap(find.text(l10n.commonSubmit));
    await tester.pumpAndSettle();

    expect(results, ['12345678']);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('takes the focus and submits with Enter', (tester) async {
    final results = await open(tester);

    // No tap on the field first: typing goes to whatever has the focus.
    tester.testTextInput.enterText('12345678');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(results, ['12345678']);
  });

  testWidgets('returns null when cancelled', (tester) async {
    final results = await open(tester);

    await tester.enterText(find.byType(TextField), '12345678');
    await tester.tap(find.text(l10n.commonCancel));
    await tester.pumpAndSettle();

    expect(results, [null]);
  });

  testWidgets('says the password was wrong only on a retry', (tester) async {
    await open(tester);
    expect(find.text(l10n.errorWrongPassword), findsNothing);
    await tester.tap(find.text(l10n.commonCancel));
    await tester.pumpAndSettle();

    await open(tester, isRetry: true);
    expect(find.text(l10n.errorWrongPassword), findsOneWidget);
  });
}
