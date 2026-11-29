import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'helpers/velin_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rotates a PDF from the Tools page', (tester) async {
    final app = await startVelin(tester);
    final pdf = await app.createSamplePdf();
    final output = File(p.join(app.root.path, 'sample_rotated.pdf'));

    await tester.tap(find.text(l10n.navigationTools));
    await pumpUntilFound(tester, find.text(l10n.toolsRotatePdf));
    await tester.tap(find.text(l10n.toolsRotatePdf).first);
    await pumpUntilFound(tester, find.text(l10n.toolsChooseFile));

    // The native dialog can't be clicked; it answers with the sample.
    app.filePicker.nextFile = pdf.path;
    await tester.tap(find.text(l10n.toolsChooseFile));

    // The output defaults to the input's folder and a "_rotated" name.
    await pumpUntilFound(tester, find.byIcon(Icons.rotate_right));
    await tester.tap(find.byIcon(Icons.rotate_right));

    await pumpUntil(
      tester,
      () => output.existsSync() && output.lengthSync() > 0,
      description: '${output.path} is written',
    );
  });
}
