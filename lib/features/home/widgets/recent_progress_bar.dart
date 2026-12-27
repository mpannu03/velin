import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/theme/theme.dart';

/// A thin reading-progress bar: a highlighter stroke with an ink line where
/// the reader stopped.
class RecentProgressBar extends StatelessWidget {
  const RecentProgressBar({required this.value, super.key, this.height = 4});

  final double value;
  final double height;

  static const _edgeWidth = 2.0;

  /// Leaves room for the ink line on the first pages of a long book.
  static const _minStroke = 0.03;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final fraction = value.clamp(0.0, 1.0);

    return Semantics(
      value: '${(fraction * 100).round()}%',
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: math.max(fraction, _minStroke),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.marker,
                border: BorderDirectional(
                  end: BorderSide(color: palette.markerEdge, width: _edgeWidth),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
