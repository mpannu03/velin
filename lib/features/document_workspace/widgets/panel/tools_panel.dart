import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

/// The tools that work on the open document.
class ToolsPanel extends StatelessWidget {
  const ToolsPanel({required this.onToolSelected, super.key});

  final ValueChanged<ToolDefinition> onToolSelected;

  static const List<ToolDefinition> tools = [
    ToolRegistry.extractPdf,
    ToolRegistry.splitPdf,
    ToolRegistry.mergePdf,
    ToolRegistry.rotatePdf,
    ToolRegistry.compressPdf,
    ToolRegistry.protectPdf,
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final tool in tools)
          ToolCard(tool: tool, onTap: () => onToolSelected(tool)),
      ],
    );
  }
}
