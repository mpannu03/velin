import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/registry/registry.dart';
import 'package:velin/features/tools/widgets/tool_tile.dart';
import 'package:velin/shared/theme/theme.dart';

/// One group of the Tools page: a heading over its tools as tiles, four in
/// a row or fewer on a narrow window.
class ToolCategorySection extends StatelessWidget {
  const ToolCategorySection({
    super.key,
    required this.category,
    required this.tools,
    required this.onToolTap,
  });

  final ToolCategory category;
  final List<ToolDefinition> tools;
  final ValueChanged<ToolDefinition> onToolTap;

  static const _minTileWidth = 240.0;
  static const _maxColumns = 4;
  static const double _gap = AppSpacing.md;

  @override
  Widget build(BuildContext context) {
    if (tools.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          category.label(context),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final fit = (constraints.maxWidth + _gap) ~/ (_minTileWidth + _gap);
            final columns = fit.clamp(1, _maxColumns);

            return Column(
              spacing: _gap,
              children: [
                for (var i = 0; i < tools.length; i += columns)
                  _row(tools.skip(i).take(columns).toList(), columns),
              ],
            );
          },
        ),
      ],
    );
  }

  /// Tiles of one height; empty places keep a short last row aligned.
  Widget _row(List<ToolDefinition> row, int columns) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          for (var i = 0; i < columns; i++)
            Expanded(
              child: i < row.length
                  ? ToolTile(tool: row[i], onTap: () => onToolTap(row[i]))
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
