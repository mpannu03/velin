import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/extensions/extensions.dart';

import 'package:velin/shared/widgets/dialogs/result_dialog.dart';

/// Asks for a document's password. Completes with what was typed, or `null`
/// when the dialog is cancelled.
///
/// Set [isRetry] when the previous password was wrong, to say so.
Future<String?> showPasswordDialog({
  required BuildContext context,
  bool isRetry = false,
}) {
  var password = '';

  return showResultDialog<String>(
    context: context,
    title: context.l10n.dialogEnterPassword,
    content: Builder(
      builder: (dialogContext) => TextField(
        autofocus: true,
        obscureText: true,
        decoration: InputDecoration(
          labelText: context.l10n.commonPassword,
          errorText: isRetry ? context.l10n.errorWrongPassword : null,
        ),
        onChanged: (value) => password = value,
        onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
      ),
    ),
    onSubmit: (_) => password,
  );
}
