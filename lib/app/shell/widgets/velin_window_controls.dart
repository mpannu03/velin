import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:velin/platform/window/app_window.dart';
import 'package:velin/shared/theme/theme.dart';

class VelinWindowControls extends StatelessWidget {
  const VelinWindowControls({super.key, this.window});

  final AppWindow? window;

  AppWindow get _window => window ?? AppWindow.instance;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MinimiseButton(window: _window),
        _ResizeButton(window: _window),
        _CloseButton(window: _window),
      ],
    );
  }
}

class _MinimiseButton extends StatelessWidget {
  const _MinimiseButton({required this.window});

  final AppWindow window;

  @override
  Widget build(BuildContext context) {
    return _WindowButtonShell(icon: Icons.remove, onPressed: window.minimize);
  }
}

class _ResizeButton extends StatefulWidget {
  const _ResizeButton({required this.window});

  final AppWindow window;

  @override
  State<_ResizeButton> createState() => _ResizeButtonState();
}

class _ResizeButtonState extends State<_ResizeButton> {
  bool? _isMaximized;

  @override
  void initState() {
    super.initState();
    widget.window.addListener(_syncState);
    unawaited(_load());
  }

  @override
  void dispose() {
    widget.window.removeListener(_syncState);
    super.dispose();
  }

  void _syncState() {
    if (!mounted) return;
    unawaited(_load());
  }

  Future<void> _load() async {
    final maximized = await widget.window.isMaximized();
    if (!mounted || maximized == _isMaximized) return;
    setState(() => _isMaximized = maximized);
  }

  Future<void> _toggle() async {
    if (_isMaximized == null) return;

    if (_isMaximized == true) {
      await widget.window.unmaximize();
    } else {
      await widget.window.maximize();
    }

    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final icon = (_isMaximized ?? false)
        ? Icons.filter_none
        : Icons.crop_square;

    return _WindowButtonShell(
      icon: icon,
      onPressed: _toggle,
      iconSize: (_isMaximized ?? false) ? 12 : 16,
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.window});

  final AppWindow window;

  @override
  Widget build(BuildContext context) {
    return _WindowButtonShell(
      icon: Icons.close,
      onPressed: window.close,
      // The Windows close-button red, with a white glyph.
      hoverColor: const Color(0xFFC42B1C),
      hoverIconColor: Colors.white,
    );
  }
}

class _WindowButtonShell extends StatefulWidget {
  const _WindowButtonShell({
    required this.icon,
    required this.onPressed,
    this.hoverColor,
    this.hoverIconColor,
    this.iconSize,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color? hoverColor;
  final Color? hoverIconColor;
  final double? iconSize;

  @override
  State<_WindowButtonShell> createState() => _WindowButtonShellState();
}

class _WindowButtonShellState extends State<_WindowButtonShell> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          width: AppDimensions.desktopControlButtonWidth,
          height: AppDimensions.desktopRibbonHeight,
          color: _hovered
              ? widget.hoverColor ?? palette.onFrame.withValues(alpha: 0.12)
              : Colors.transparent,
          alignment: Alignment.center,
          child: Icon(
            widget.icon,
            size: widget.iconSize ?? 16,
            color: _hovered && widget.hoverIconColor != null
                ? widget.hoverIconColor
                : palette.onFrame,
          ),
        ),
      ),
    );
  }
}
