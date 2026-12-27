import 'package:material_ui/material_ui.dart';

/// The text of one [ButtonSegment]. Stays on one line: where a large text
/// scale or a long translation does not fit, it shrinks instead of breaking
/// in the middle of a word.
class SegmentLabel extends StatelessWidget {
  const SegmentLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false),
    );
  }
}
