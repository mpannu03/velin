import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/app/shell/widgets/widgets.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:window_manager/window_manager.dart';

/// Desktop window chrome: a dark frame with the title bar (app menu, open
/// documents as [tabs], window controls) on top and the section
/// [navigation] on the left. The page content is a sheet inside it.
/// Files dropped anywhere on the window are opened.
class DesktopShell extends StatelessWidget {
  const DesktopShell({
    required this.tabs,
    required this.navigation,
    required this.child,
    super.key,
  });

  final Widget tabs;
  final Widget navigation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FileDropTarget(
      child: ColoredBox(
        color: AppPalette.of(context).frame,
        child: Column(
          children: [
            _TitleBar(tabs: tabs),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  navigation,
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(AppRadius.sheet),
                      ),
                      child: Material(
                        color: Theme.of(context).colorScheme.surface,
                        child: child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.tabs});

  final Widget tabs;

  /// Always left free next to the tabs, to move the window by.
  static const _minDragWidth = 48.0;

  @override
  Widget build(BuildContext context) {
    // macOS shows the commands in the native menu bar instead.
    final showAppMenu = defaultTargetPlatform != TargetPlatform.macOS;

    return SizedBox(
      height: AppDimensions.desktopRibbonHeight,
      child: Row(
        children: [
          if (showAppMenu)
            const AppMenuButton()
          else
            const SizedBox(width: AppDimensions.desktopRailWidth),
          Expanded(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DragToMoveArea(child: SizedBox.expand()),
                ),
                // The tabs start where the sheet's rounded corner ends, so
                // the selected one joins it without a notch.
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppRadius.sheet,
                    right: _minDragWidth,
                  ),
                  child: Align(alignment: Alignment.bottomLeft, child: tabs),
                ),
              ],
            ),
          ),
          const VelinWindowControls(),
        ],
      ),
    );
  }
}
