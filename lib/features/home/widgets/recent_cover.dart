import 'package:material_ui/material_ui.dart';
import 'package:velin/features/home/view/home_actions.dart';
import 'package:velin/features/home/widgets/recent_thumbnail.dart';
import 'package:velin/shared/theme/theme.dart';

/// The first page of a recent document, lying on the sheet: a hairline
/// edge and a soft shadow that lifts a little when [isLifted].
class RecentCover extends StatelessWidget {
  const RecentCover({
    required this.path,
    required this.width,
    required this.loader,
    this.isLifted = false,
    super.key,
  });

  final String path;
  final double width;
  final RecentThumbnailLoader loader;
  final bool isLifted;

  /// Close to A4 / Letter portrait.
  static const _heightRatio = 1.34;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.page);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: width,
      height: width * _heightRatio,
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: isLifted ? colors.outline : colors.outlineVariant,
        ),
      ),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: isLifted ? 0.24 : 0.14),
            blurRadius: isLifted ? 24 : 16,
            offset: Offset(0, isLifted ? 8 : 5),
          ),
        ],
      ),
      child: RecentThumbnail(
        path: path,
        loader: loader,
        borderRadius: AppRadius.page,
      ),
    );
  }
}
