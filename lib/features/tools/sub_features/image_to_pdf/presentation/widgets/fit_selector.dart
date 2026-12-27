import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/widgets/widgets.dart';

class FitSelector extends StatelessWidget {
  const FitSelector({super.key, required this.fit, required this.onFitChanged});

  final ImageToPdfFit fit;
  final ValueChanged<ImageToPdfFit> onFitChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<ImageToPdfFit>(
          key: const ValueKey('image-to-pdf-fit'),
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          segments: [
            ButtonSegment(
              value: ImageToPdfFit.contain,
              label: SegmentLabel(l10n.toolsImageToPdfFitContain),
            ),
            ButtonSegment(
              value: ImageToPdfFit.cover,
              label: SegmentLabel(l10n.toolsImageToPdfFitCover),
            ),
            ButtonSegment(
              value: ImageToPdfFit.stretch,
              label: SegmentLabel(l10n.toolsImageToPdfFitStretch),
            ),
          ],
          selected: {fit},
          onSelectionChanged: (selection) => onFitChanged(selection.first),
        ),
        const SizedBox(height: AppSpacing.sm),
        HelperText(l10n.toolsImageToPdfFitHelper),
      ],
    );
  }
}
