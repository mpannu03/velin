import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ToolsMobileLayout extends StatelessWidget {
  const ToolsMobileLayout({required this.onToolTap, super.key});

  final void Function(ToolDefinition tool, String? filePath) onToolTap;

  @override
  Widget build(BuildContext context) {
    return const MobileLayoutPlaceholder();
  }
}
