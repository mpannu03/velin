import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/domain/domain.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ColorModeSelector extends StatelessWidget {
  const ColorModeSelector({
    super.key,
    required this.colorMode,
    required this.onColorModeChanged,
  });

  final PdfImageColorMode colorMode;
  final ValueChanged<PdfImageColorMode> onColorModeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SegmentedButton<PdfImageColorMode>(
      showSelectedIcon: false,
      expandedInsets: EdgeInsets.zero,
      segments: [
        ButtonSegment(
          value: PdfImageColorMode.color,
          label: SegmentLabel(l10n.toolsPdfToImageColorModeColor),
        ),
        ButtonSegment(
          value: PdfImageColorMode.grayscale,
          label: SegmentLabel(l10n.toolsPdfToImageColorModeGreyscale),
        ),
      ],
      selected: {colorMode},
      onSelectionChanged: (selection) {
        onColorModeChanged(selection.first);
      },
    );
  }
}
