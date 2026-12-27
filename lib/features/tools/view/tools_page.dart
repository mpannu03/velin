import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/widgets/widgets.dart';

class ToolsPage extends StatelessWidget {
  const ToolsPage({this.openFile, super.key});

  /// Path of the document open in the reader; tools can start with it.
  final String? openFile;

  @override
  Widget build(BuildContext context) {
    void onToolTap(ToolDefinition tool, String? filePath) =>
        context.push(tool.routeFor(filePath));

    return ResponsiveLayout(
      desktop: ToolsDesktopLayout(openFile: openFile, onToolTap: onToolTap),
      mobilePortrait: ToolsMobileLayout(onToolTap: onToolTap),
    );
  }
}
