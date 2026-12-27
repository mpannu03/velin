import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// Stands in for a screen whose mobile layout is not built yet.
class MobileLayoutPlaceholder extends StatelessWidget {
  const MobileLayoutPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Text(
          context.l10n.mobileLayoutUnavailable,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
