import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';

import '../../../helpers/helpers.dart';

void main() {
  group('ToolCategorySection', () {
    testWidgets('renders nothing when tools are empty', (tester) async {
      await pumpApp(
        tester,
        const ToolCategorySection(
          category: ToolCategory.arrange,
          tools: [],
          onToolTap: _noop,
        ),
      );

      expect(find.byType(ToolCategorySection), findsOneWidget);
      expect(find.byType(ToolTile), findsNothing);
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('renders the category label as a heading', (tester) async {
      final tools = [
        _createTool(ToolId.mergePdf),
        _createTool(ToolId.splitPdf),
        _createTool(ToolId.rotatePdf),
      ];

      await pumpApp(
        tester,
        ToolCategorySection(
          category: ToolCategory.arrange,
          tools: tools,
          onToolTap: _noop,
        ),
      );

      final context = tester.element(find.byType(ToolCategorySection));

      expect(find.text(ToolCategory.arrange.label(context)), findsOneWidget);
    });

    testWidgets('renders one ToolTile for each tool', (tester) async {
      final tools = [
        _createTool(ToolId.mergePdf),
        _createTool(ToolId.splitPdf),
        _createTool(ToolId.rotatePdf),
      ];

      await pumpApp(
        tester,
        ToolCategorySection(
          category: ToolCategory.arrange,
          tools: tools,
          onToolTap: _noop,
        ),
      );

      expect(find.byType(ToolTile), findsNWidgets(tools.length));
    });

    testWidgets('renders each tool in the section', (tester) async {
      final tools = [
        _createTool(ToolId.mergePdf),
        _createTool(ToolId.splitPdf),
      ];

      await pumpApp(
        tester,
        ToolCategorySection(
          category: ToolCategory.arrange,
          tools: tools,
          onToolTap: _noop,
        ),
      );

      final sectionContext = tester.element(find.byType(ToolCategorySection));

      for (final tool in tools) {
        final title = tool.title(sectionContext);

        expect(find.widgetWithText(ToolTile, title), findsOneWidget);
      }
    });

    testWidgets('forwards the tapped tool to onToolTap', (tester) async {
      final firstTool = _createTool(ToolId.mergePdf);
      final secondTool = _createTool(ToolId.splitPdf);

      ToolDefinition? tappedTool;

      await pumpApp(
        tester,
        ToolCategorySection(
          category: ToolCategory.arrange,
          tools: [firstTool, secondTool],
          onToolTap: (tool) => tappedTool = tool,
        ),
      );

      final cards = find.byType(ToolTile);

      await tester.tap(cards.at(1));
      await tester.pump();

      expect(tappedTool, same(secondTool));
    });

    testWidgets('renders the correct number of cards for a single tool', (
      tester,
    ) async {
      final tool = _createTool(ToolId.mergePdf);

      await pumpApp(
        tester,
        ToolCategorySection(
          category: ToolCategory.arrange,
          tools: [tool],
          onToolTap: _noop,
        ),
      );

      expect(find.byType(ToolTile), findsOneWidget);
    });
  });
}

ToolDefinition _createTool(ToolId id) {
  return ToolDefinition(
    id: id,
    category: ToolCategory.arrange,
    icon: Icons.picture_as_pdf,
    route: '/tools/$id',
  );
}

void _noop(ToolDefinition tool) {}
