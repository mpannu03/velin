import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// The most used tools, one click away from Home, with a link to the rest.
/// One row of equal cells, or two on narrow windows.
class HomeQuickTools extends StatelessWidget {
  const HomeQuickTools({
    required this.onToolSelected,
    required this.onBrowseTools,
    super.key,
  });

  final ValueChanged<ToolDefinition> onToolSelected;
  final VoidCallback onBrowseTools;

  static const List<ToolDefinition> tools = [
    ToolRegistry.mergePdf,
    ToolRegistry.splitPdf,
    ToolRegistry.compressPdf,
    ToolRegistry.extractPdf,
    ToolRegistry.protectPdf,
  ];

  static const _oneRowBreakpoint = 960.0;
  static const double _gap = AppSpacing.md;

  @override
  Widget build(BuildContext context) {
    // The tools and the "All tools" link.
    final cells = tools.length + 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= _oneRowBreakpoint ? cells : cells ~/ 2;
        final cellWidth = ((width - _gap * (columns - 1)) / columns)
            .floorToDouble();

        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final tool in tools)
              SizedBox(
                width: cellWidth,
                child: _Cell(
                  icon: tool.icon,
                  label: tool.title(context),
                  tooltip: tool.description(context),
                  onTap: () => onToolSelected(tool),
                ),
              ),
            SizedBox(
              width: cellWidth,
              child: _Cell(
                icon: Icons.arrow_forward,
                label: context.l10n.homeAllTools,
                isLink: true,
                onTap: onBrowseTools,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tooltip,
    this.isLink = false,
  });

  final IconData icon;
  final String label;
  final String? tooltip;
  final VoidCallback onTap;

  /// Drawn as a link, without a fill and with the icon at the end.
  final bool isLink;

  static const _minHeight = 52.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isLink ? colors.primary : colors.onSurface;
    final iconWidget = Icon(icon, size: isLink ? 16 : 20, color: color);

    final cell = Material(
      color: isLink ? Colors.transparent : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                if (!isLink) ...[
                  iconWidget,
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(color: color),
                  ),
                ),
                if (isLink) ...[
                  const SizedBox(width: AppSpacing.sm),
                  iconWidget,
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return cell;
    return Tooltip(message: tooltip, child: cell);
  }
}
