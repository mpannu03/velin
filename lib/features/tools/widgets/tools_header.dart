import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/widgets/widgets.dart';

/// Title of the Tools page with a search box that narrows the list and,
/// while a document is open, the choice to start the tools with it.
class ToolsHeader extends StatelessWidget {
  const ToolsHeader({
    required this.onQueryChanged,
    required this.useOpenFile,
    required this.onUseOpenFileChanged,
    this.openFile,
    super.key,
  });

  final ValueChanged<String> onQueryChanged;

  /// Path of the document open in the reader, if any.
  final String? openFile;

  /// Whether tools start with [openFile].
  final bool useOpenFile;
  final ValueChanged<bool> onUseOpenFileChanged;

  static const _maxNameWidth = 280.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final openFile = this.openFile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.navigationTools,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    openFile != null && useOpenFile
                        ? l10n.toolsIntroWithDocument
                        : l10n.toolsIntro,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xl),
            SearchField(
              hintText: l10n.toolsSearchHint,
              onChanged: onQueryChanged,
            ),
          ],
        ),
        if (openFile != null) ...[
          const SizedBox(height: AppSpacing.xl),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxNameWidth),
                  child: Text(
                    p.basenameWithoutExtension(openFile),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              ButtonSegment(
                value: false,
                label: SegmentLabel(l10n.toolsSourceOther),
              ),
            ],
            selected: {useOpenFile},
            onSelectionChanged: (value) => onUseOpenFileChanged(value.single),
          ),
        ],
      ],
    );
  }
}
