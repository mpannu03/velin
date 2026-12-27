import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/features/reader/widgets/mobile_document_switcher.dart';

import '../../../helpers/helpers.dart';

void main() {
  group('MobileDocumentSwitcher', () {
    testWidgets('says when no document is open', (tester) async {
      await pumpApp(
        tester,
        MobileDocumentSwitcher(
          documents: const [],
          selectedDocument: null,
          onDocumentSelected: (_) {},
          onDocumentClosed: (_) {},
        ),
      );

      expect(find.text(testL10n.readerNoDocumentOpen), findsOneWidget);
    });

    testWidgets('closes a document from the list', (tester) async {
      final document = Document(path: '/docs/a.pdf', type: DocumentType.pdf);
      Document? closed;
      await pumpApp(
        tester,
        MobileDocumentSwitcher(
          documents: [document],
          selectedDocument: document,
          onDocumentSelected: (_) {},
          onDocumentClosed: (value) => closed = value,
        ),
      );

      await tester.tap(find.byType(DropdownButton<Document>));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(testL10n.commonClose).last);

      expect(closed, document);
    });
  });
}
