import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/error/app_failure.dart';
import 'package:velin/features/document_workspace/widgets/document_open_error.dart';
import 'package:velin/l10n/app_localizations_en.dart';

import '../../../helpers/helpers.dart';

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('says why the document did not open, and offers a retry', (
    tester,
  ) async {
    var retries = 0;
    await pumpApp(
      tester,
      DocumentOpenError(
        failure: const CorruptDocumentFailure(),
        onRetry: () => retries++,
      ),
    );

    expect(find.text(l10n.workspaceOpenFailedTitle), findsOneWidget);
    expect(find.text(l10n.errorCorruptDocument), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, l10n.commonTryAgain));
    expect(retries, 1);
  });

  testWidgets('offers to enter the password of a locked document', (
    tester,
  ) async {
    var retries = 0;
    await pumpApp(
      tester,
      DocumentOpenError(
        failure: const PasswordRequiredFailure(),
        onRetry: () => retries++,
      ),
    );

    expect(find.text(l10n.workspaceOpenPasswordTitle), findsOneWidget);
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.workspaceOpenEnterPassword),
    );
    expect(retries, 1);
  });
}
