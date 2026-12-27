import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// Every tool, grouped by what it is for; the search box narrows the list
/// by name or description.
class ToolsDesktopLayout extends StatefulWidget {
  const ToolsDesktopLayout({required this.onToolTap, this.openFile, super.key});

  /// Path of the document open in the reader, if any.
  final String? openFile;

  /// Opens a tool, starting with a file when one is given.
  final void Function(ToolDefinition tool, String? filePath) onToolTap;

  @override
  State<ToolsDesktopLayout> createState() => _ToolsDesktopLayoutState();
}

class _ToolsDesktopLayoutState extends State<ToolsDesktopLayout> {
  String _query = '';
  bool _useOpenFile = true;

  bool _matches(ToolDefinition tool, String query) {
    if (query.isEmpty) return true;
    return tool.title(context).toLowerCase().contains(query) ||
        tool.description(context).toLowerCase().contains(query);
  }

  void _openTool(ToolDefinition tool) =>
      widget.onToolTap(tool, _useOpenFile ? widget.openFile : null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _query.trim().toLowerCase();
    final tools = ToolRegistry.all.where((t) => _matches(t, query)).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl + AppSpacing.md,
        vertical: AppSpacing.xxl + AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolsHeader(
            onQueryChanged: (value) => setState(() => _query = value),
            openFile: widget.openFile,
            useOpenFile: _useOpenFile,
            onUseOpenFileChanged: (value) =>
                setState(() => _useOpenFile = value),
          ),
          if (tools.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Text(
                context.l10n.toolsNoMatches(_query.trim()),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final category in ToolCategory.values)
            if (tools.where((t) => t.category == category).toList()
                case final group when group.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxl),
              ToolCategorySection(
                category: category,
                tools: group,
                onToolTap: _openTool,
              ),
            ],
        ],
      ),
    );
  }
}
