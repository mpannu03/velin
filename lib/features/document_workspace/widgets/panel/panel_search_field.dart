import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/theme/theme.dart';

/// The search box at the top of a side panel: Enter or the magnifier
/// submits, the cross clears.
class PanelSearchField extends StatelessWidget {
  const PanelSearchField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.clearTooltip,
    required this.onSubmitted,
    required this.onCleared,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String clearTooltip;
  final VoidCallback onSubmitted;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.lg);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => onSubmitted(),
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: IconButton(
            onPressed: onSubmitted,
            tooltip: hintText,
            icon: const Icon(Icons.search, size: 18),
          ),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: onCleared,
                  tooltip: clearTooltip,
                  icon: const Icon(Icons.close, size: 16),
                ),
          filled: true,
          fillColor: colors.surfaceContainer,
          border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: colors.primary),
          ),
        ),
      ),
    );
  }
}
