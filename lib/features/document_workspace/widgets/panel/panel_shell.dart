import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/theme/theme.dart';

/// The frame every side panel shares: a title, a close button and the
/// panel's [child].
class PanelShell extends StatelessWidget {
  const PanelShell({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;

  final Widget child;

  final Widget? trailing;

  static const width = 340.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Flat: the layout separates it from the page with a hairline. A
    // Material (not a ColoredBox) so list rows' hover and ink show.
    return Material(
      color: theme.colorScheme.surface,
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg + AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg + AppSpacing.xs,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
