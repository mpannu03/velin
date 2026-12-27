import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/domain/domain.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/presentation/widgets/widgets.dart';
import 'package:velin/features/tools/widgets/widgets.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

class ResolutionEditor extends StatelessWidget {
  const ResolutionEditor({
    super.key,
    required this.quality,
    required this.onQualityChanged,
    required this.supportsQuality,
    required this.dpi,
    required this.onDpiChanged,
  });

  final int quality;
  final ValueChanged<int> onQualityChanged;
  final bool supportsQuality;

  final int dpi;
  final ValueChanged<int> onDpiChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                l10n.toolsPdfToImageDpiLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            DropdownButton<int>(
              key: const ValueKey('pdf-to-image-dpi'),
              value: dpi,
              onChanged: (value) {
                if (value != null) {
                  onDpiChanged(value);
                }
              },
              items: [
                for (final dpi in PdfToImageInput.supportedDpi)
                  DropdownMenuItem(
                    value: dpi,
                    child: Text(context.l10n.toolsPdfToImageDpiValue(dpi)),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        HelperText(l10n.toolsPdfToImageDpiHelper),
        const SizedBox(height: AppSpacing.lg),
        ImageQualityEditor(
          quality: quality,
          onQualityChanged: onQualityChanged,
          supportsQuality: supportsQuality,
        ),
      ],
    );
  }
}
