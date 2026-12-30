import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/error/app_failure.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// Shown instead of the document when it could not be opened.
class DocumentOpenError extends StatelessWidget {
  const DocumentOpenError({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final AppFailure failure;
  final VoidCallback onRetry;

  static const double _maxWidth = 360;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final needsPassword = failure is PasswordRequiredFailure;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                needsPassword ? Symbols.lock : Symbols.error,
                size: AppSpacing.xxl,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                needsPassword
                    ? l10n.workspaceOpenPasswordTitle
                    : l10n.workspaceOpenFailedTitle,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                needsPassword
                    ? l10n.workspaceOpenPasswordDescription
                    : failure.message(l10n),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: onRetry,
                child: Text(
                  needsPassword
                      ? l10n.workspaceOpenEnterPassword
                      : l10n.commonTryAgain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
