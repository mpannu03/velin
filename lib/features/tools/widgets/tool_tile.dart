import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/registry/registry.dart';
import 'package:velin/features/tools/widgets/tool_diagram.dart';
import 'package:velin/shared/theme/theme.dart';

/// A tool on the Tools page: a drawing of what it does over its name and a
/// short description.
class ToolTile extends StatelessWidget {
  const ToolTile({required this.tool, required this.onTap, super.key});

  final ToolDefinition tool;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToolDiagram(tool: tool.id),
              const SizedBox(height: AppSpacing.md),
              Text(
                tool.title(context),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                tool.description(context),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
