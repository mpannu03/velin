import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/theme/theme.dart';

/// A titled group of [SettingRow]s on one card.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        Material(
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) const Divider(),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One setting: what it does, and its [control] at the end of the row, or
/// below the text where the row is too narrow for both.
class SettingRow extends StatelessWidget {
  const SettingRow({
    required this.title,
    required this.description,
    required this.control,
    super.key,
  });

  final String title;
  final String description;
  final Widget control;

  static const _sideBySideWidth = 640.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xxs,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        Text(
          description,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _sideBySideWidth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [text, control],
            );
          }
          return Row(
            spacing: AppSpacing.xl,
            children: [
              Expanded(child: text),
              control,
            ],
          );
        },
      ),
    );
  }
}
