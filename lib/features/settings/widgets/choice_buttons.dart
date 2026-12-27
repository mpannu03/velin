import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/widgets/widgets.dart';

/// Picks one of a few options, all visible side by side.
class ChoiceButtons<T> extends StatelessWidget {
  const ChoiceButtons({
    required this.selected,
    required this.labels,
    required this.onChanged,
    super.key,
  });

  final T selected;

  /// The options in display order, with their text.
  final Map<T, String> labels;
  final ValueChanged<T> onChanged;

  /// The same for every group, so they line up under each other. Text that
  /// does not fit shrinks (see [SegmentLabel]).
  static const _width = 400.0;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _width),
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        expandedInsets: EdgeInsets.zero,
        segments: [
          for (final MapEntry(key: value, value: label) in labels.entries)
            ButtonSegment(value: value, label: SegmentLabel(label)),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onChanged(selection.first),
      ),
    );
  }
}
