import 'package:material_ui/material_ui.dart';
import 'package:velin/app/navigation/app_navigation.dart';
import 'package:velin/shared/theme/theme.dart';

/// The side rail of the window frame. The reader has no entry: its open
/// documents are the tabs in the title bar. Settings sits apart at the foot.
class DesktopNavigation extends StatelessWidget {
  const DesktopNavigation({
    required this.selectedItem,
    required this.onItemSelected,
    super.key,
  });

  final AppNavigationItem selectedItem;
  final ValueChanged<AppNavigationItem> onItemSelected;

  static const List<AppNavigationItem> _items = [
    AppNavigationItem.home,
    AppNavigationItem.tools,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppDimensions.desktopRailWidth,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          children: [
            for (final item in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _buildItem(item),
              ),
            const Spacer(),
            _buildItem(AppNavigationItem.settings),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(AppNavigationItem item) => _RailItem(
    item: item,
    selected: item == selectedItem,
    onPressed: () => onItemSelected(item),
  );
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.item,
    required this.selected,
    required this.onPressed,
  });

  final AppNavigationItem item;
  final bool selected;
  final VoidCallback onPressed;

  static const _size = 52.0;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final foreground = selected ? palette.onFrameSelected : palette.onFrame;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? palette.frameSelected : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          hoverColor: palette.onFrame.withValues(alpha: 0.12),
          focusColor: palette.onFrame.withValues(alpha: 0.2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _size),
            child: SizedBox(
              width: _size,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item.icon,
                    size: AppDimensions.iconButtonSize,
                    color: foreground,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.label(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
