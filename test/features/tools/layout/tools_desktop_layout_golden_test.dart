import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../helpers/golden.dart';

void main() {
  viewGoldenTest(
    'tools page while a document is open',
    fileName: 'tools_open_document',
    size: const Size(1280, 860),
    builder: () => ToolsDesktopLayout(
      openFile: '/home/ada/Documents/Pride and Prejudice.pdf',
      onToolTap: (_, _) {},
    ),
  );

  viewGoldenTest(
    'tools page in a small window without a document',
    fileName: 'tools_small_window',
    size: const Size(720, 560),
    builder: () => ToolsDesktopLayout(onToolTap: (_, _) {}),
  );
}
