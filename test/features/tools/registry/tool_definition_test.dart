import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';

import '../../../helpers/helpers.dart';

void main() {
  group('ToolDefinition', () {
    test('stores supplied values', () {
      const tool = ToolDefinition(
        id: ToolId.mergePdf,
        category: ToolCategory.arrange,
        icon: Icons.merge_type,
        route: '/tools/merge-pdf',
      );

      expect(tool.id, ToolId.mergePdf);
      expect(tool.category, ToolCategory.arrange);
      expect(tool.icon, Icons.merge_type);
      expect(tool.route, '/tools/merge-pdf');
    });

    test('routeFor carries the file, whatever its name', () {
      const path = r'C:\docs\50% off & more+ñ #1.pdf';

      final uri = Uri.parse(ToolRegistry.splitPdf.routeFor(path));

      expect(uri.path, ToolRegistry.splitPdf.route);
      expect(uri.queryParameters[ToolDefinition.fileParameter], path);
    });

    test('routeFor is the plain route without a file to start with', () {
      expect(ToolRegistry.splitPdf.routeFor(null), ToolRegistry.splitPdf.route);
      // Works on pictures, so a PDF is no use to it.
      expect(
        ToolRegistry.imageToPdf.routeFor('/docs/a.pdf'),
        ToolRegistry.imageToPdf.route,
      );
    });
  });

  group('ToolDefinitionX', () {
    testWidgets('every tool has a title', (tester) async {
      await pumpApp(tester, const SizedBox());

      final context = tester.element(find.byType(SizedBox));

      for (final id in ToolId.values) {
        final tool = ToolDefinition(
          id: id,
          category: ToolCategory.arrange,
          icon: Icons.build,
          route: '/tools/test',
        );

        expect(tool.title(context), isNotEmpty);
      }
    });

    testWidgets('every tool has a description', (tester) async {
      await pumpApp(tester, const SizedBox());

      final context = tester.element(find.byType(SizedBox));

      for (final id in ToolId.values) {
        final tool = ToolDefinition(
          id: id,
          category: ToolCategory.arrange,
          icon: Icons.build,
          route: '/tools/test',
        );

        expect(tool.description(context), isNotEmpty);
      }
    });
  });

  group('ToolCategoryX', () {
    testWidgets('every category has a label', (tester) async {
      await pumpApp(tester, const SizedBox());

      final context = tester.element(find.byType(SizedBox));

      for (final category in ToolCategory.values) {
        expect(category.label(context), isNotEmpty);
      }
    });
  });
}
