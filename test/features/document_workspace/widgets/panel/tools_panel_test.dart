import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/document_workspace/widgets/panel/tools_panel.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../../helpers/helpers.dart';

void main() {
  testWidgets('ToolsPanel offers tools that take the open document', (
    tester,
  ) async {
    final selected = <ToolDefinition>[];
    await pumpApp(tester, ToolsPanel(onToolSelected: selected.add));

    await tester.tap(find.text(testL10n.toolsRotatePdf));

    expect(selected, [ToolRegistry.rotatePdf]);
    expect(ToolsPanel.tools.every((tool) => tool.takesPdf), isTrue);
  });
}
