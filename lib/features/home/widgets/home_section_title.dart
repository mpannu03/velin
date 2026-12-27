import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// The "Open a file" button; shows progress while a file is opening.
class HomeOpenButton extends StatelessWidget {
  const HomeOpenButton({
    required this.isOpening,
    required this.onPressed,
    this.isPrimary = true,
    super.key,
  });

  final bool isOpening;
  final VoidCallback onPressed;

  /// Outlined instead of filled when something else is the main action.
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onTap = isOpening ? null : onPressed;
    final icon = isOpening
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.folder_open_outlined, size: 18);
    final label = Text(isOpening ? l10n.homeOpening : l10n.homeOpenDocument);

    return isPrimary
        ? FilledButton.icon(onPressed: onTap, icon: icon, label: label)
        : OutlinedButton.icon(onPressed: onTap, icon: icon, label: label);
  }
}

/// Heading of a Home section, with an optional muted [count].
class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle(this.title, {this.count, super.key});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$count',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
