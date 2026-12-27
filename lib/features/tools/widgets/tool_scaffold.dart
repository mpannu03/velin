import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// The frame of a tool page on desktop.
///
/// The left side holds the title and what the tool works on ([child]:
/// the file pickers), using the window's width. The right side is a
/// settings pane: the [settings] sections stacked with space between them,
/// and the [action] pinned at the bottom so it is always in reach.
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({
    required this.title,
    required this.child,
    this.description,
    this.onBack,
    this.trailing,
    this.settings = const [],
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final VoidCallback? onBack;

  /// Shown at the end of the title, e.g. an "Add files" button.
  final Widget? trailing;

  /// The input of the tool, e.g. the file picker.
  final Widget child;

  /// Option sections shown in the settings pane, top to bottom.
  final List<Widget> settings;

  /// The tool's action bar, pinned to the bottom of the settings pane.
  final Widget? action;

  static const settingsPaneWidth = 360.0;

  /// Below this width the settings pane and the margins shrink, so the files
  /// keep a usable share of a small window.
  static const _compactWidth = 900.0;
  static const _compactPaneWidth = 320.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _build(isCompact: constraints.maxWidth < _compactWidth),
    );
  }

  Widget _build({required bool isCompact}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact
                  ? AppSpacing.xl
                  : AppSpacing.xxl + AppSpacing.md,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TitleBlock(
                  title: title,
                  description: description,
                  onBack: onBack,
                  trailing: trailing,
                  isCompact: isCompact,
                ),
                const SizedBox(height: AppSpacing.xl),
                child,
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        SizedBox(
          width: isCompact ? _compactPaneWidth : settingsPaneWidth,
          child: _SettingsPane(settings: settings, action: action),
        ),
      ],
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.title,
    required this.isCompact,
    this.description,
    this.onBack,
    this.trailing,
  });

  final String title;
  final String? description;
  final VoidCallback? onBack;
  final Widget? trailing;

  /// Puts [trailing] under the title instead of at its end.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A "← Tools" link above the title, at the normal button size.
        // Shifted by the theme's button padding so the arrow sits on the
        // title's edge.
        Transform.translate(
          offset: const Offset(-AppSpacing.md, 0),
          child: TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(context.l10n.navigationTools),
            style: TextButton.styleFrom(
              foregroundColor: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(title, style: theme.textTheme.headlineMedium),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            description!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [titles, ?trailing],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: titles),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.lg),
          trailing!,
        ],
      ],
    );
  }
}

class _SettingsPane extends StatelessWidget {
  const _SettingsPane({required this.settings, required this.action});

  final List<Widget> settings;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ColoredBox(
      color: colors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: settings.isEmpty
                ? const _SettingsEmptyState()
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.xxl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (index, section) in settings.indexed) ...[
                          if (index > 0) const SizedBox(height: AppSpacing.xl),
                          section,
                        ],
                      ],
                    ),
                  ),
          ),
          if (action != null) ...[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: action,
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsEmptyState extends StatelessWidget {
  const _SettingsEmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune, size: 32, color: colors.outline),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.toolsSettingsEmptyTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                l10n.toolsSettingsEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
