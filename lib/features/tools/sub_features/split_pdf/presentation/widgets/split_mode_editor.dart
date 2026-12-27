import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/split_pdf/domain/domain.dart';
import 'package:velin/features/tools/sub_features/split_pdf/presentation/widgets/widgets.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/widgets/widgets.dart';

class SplitModeEditor extends StatelessWidget {
  const SplitModeEditor({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.pageCount,
    required this.onPageCountChanged,
    required this.selections,
    required this.onSelectionChanged,
    required this.onAddSelection,
    required this.onRemoveSelection,
  });

  final SplitPdfMode mode;
  final ValueChanged<SplitPdfMode> onModeChanged;

  final String pageCount;
  final ValueChanged<String> onPageCountChanged;

  final List<String> selections;
  final void Function(int index, String value) onSelectionChanged;
  final VoidCallback onAddSelection;
  final ValueChanged<int> onRemoveSelection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<SplitPdfMode>(
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          segments: [
            ButtonSegment(
              value: SplitPdfMode.byPageCount,
              label: SegmentLabel(l10n.toolsSplitModeByPageCount),
            ),
            ButtonSegment(
              value: SplitPdfMode.bySelection,
              label: SegmentLabel(l10n.toolsSplitModeBySelection),
            ),
            ButtonSegment(
              value: SplitPdfMode.extractAllPages,
              label: SegmentLabel(l10n.toolsSplitModeExtractAll),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (selection) => onModeChanged(selection.first),
        ),
        const SizedBox(height: AppSpacing.lg),
        switch (mode) {
          SplitPdfMode.byPageCount => ByPageCountEditor(
            pageCount: pageCount,
            onPageCountChanged: onPageCountChanged,
          ),
          SplitPdfMode.bySelection => BySelectionEditor(
            selections: selections,
            onSelectionChanged: onSelectionChanged,
            onAddSelection: onAddSelection,
            onRemoveSelection: onRemoveSelection,
          ),
          SplitPdfMode.extractAllPages => Text(
            l10n.toolsSplitExtractAllInfo,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        },
      ],
    );
  }
}
