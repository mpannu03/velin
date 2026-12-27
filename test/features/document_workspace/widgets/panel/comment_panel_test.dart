import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('CommentPanel', () {
    Future<void> pumpPanel(
      WidgetTester tester,
      List<Annotation> annotations, {
      void Function(Annotation)? onSelected,
    }) {
      return pumpApp(
        tester,
        CommentPanel(
          annotations: annotations,
          onAnnotationSelected: onSelected ?? (_) {},
        ),
      );
    }

    testWidgets('says when there are no comments', (tester) async {
      await pumpPanel(tester, const []);

      expect(find.text(testL10n.panelCommentsEmpty), findsOneWidget);
    });

    testWidgets('groups comments by page, in page order', (tester) async {
      await pumpPanel(tester, const [
        Annotation(id: 'a', pageNumber: 7, content: 'Later'),
        Annotation(id: 'b', pageNumber: 2, content: 'Earlier'),
        Annotation(id: 'c', pageNumber: 7, content: 'Latest'),
      ]);

      final page2 = find.text(testL10n.commonPageNumber(2));
      final page7 = find.text(testL10n.commonPageNumber(7));
      expect(page2, findsOneWidget);
      expect(page7, findsOneWidget);
      expect(
        tester.getTopLeft(page2).dy,
        lessThan(tester.getTopLeft(page7).dy),
      );
    });

    testWidgets('names a comment without text by its type, if it has one', (
      tester,
    ) async {
      await pumpPanel(tester, const [
        Annotation(id: 'a', pageNumber: 1, subject: 'Highlight'),
        Annotation(id: 'b', pageNumber: 1),
      ]);

      expect(find.text('Highlight'), findsOneWidget);
      expect(find.text(testL10n.panelCommentUntitled), findsOneWidget);
    });

    testWidgets('selects the tapped comment', (tester) async {
      const annotation = Annotation(id: 'a', pageNumber: 1, content: 'Check');
      Annotation? selected;
      await pumpPanel(tester, const [
        annotation,
      ], onSelected: (value) => selected = value);

      await tester.tap(find.text('Check'));

      expect(selected, annotation);
    });
  });
}
