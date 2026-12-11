import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:velin/engine/engine.dart';

class MockPdfViewerController extends Mock implements PdfViewerController;

class MockPdfDocument extends Mock implements PdfDocument;

class MockPdfPage extends Mock implements PdfPage;

const _dest = PdfDest(2, PdfDestCommand.fit, null);

PdfLink _link({PdfAnnotation? annotation, PdfDest? dest}) =>
    PdfLink(const [], annotation: annotation, dest: dest);

void main() {
  late MockPdfViewerController controller;
  late PdfAnnotationCapability capability;

  /// A document whose pages carry [linksPerPage], page 1 first.
  void pagesWithLinks(List<List<PdfLink>> linksPerPage) {
    final pages = [
      for (final (index, links) in linksPerPage.indexed)
        _page(index + 1, links),
    ];
    final document = MockPdfDocument();
    when(() => document.pages).thenReturn(pages);
    when(() => controller.document).thenReturn(document);
  }

  setUp(() {
    registerFallbackValue(_dest);
    controller = MockPdfViewerController();
    when(() => controller.goToDest(any())).thenAnswer((_) async => true);
    capability = PdfAnnotationCapability(controller);
  });

  test('lists annotated links on every page with their details', () async {
    pagesWithLinks([
      [
        _link(
          annotation: PdfAnnotation(
            title: 'Reviewer',
            subject: 'Typo',
            content: 'Fix this',
            creationDate: const PdfDateTime('D:20261201'),
          ),
        ),
      ],
      [_link(annotation: PdfAnnotation(content: 'Second page'))],
    ]);

    final annotations = await capability.annotations;

    expect(annotations.map((a) => (a.id, a.pageNumber)), [
      ('1-0', 1),
      ('2-0', 2),
    ]);
    final first = annotations.first;
    expect(first.title, 'Reviewer');
    expect(first.subject, 'Typo');
    expect(first.content, 'Fix this');
    expect(first.creationDate, 'D:20261201');
  });

  test('skips links without an annotation, keeping ids by position', () async {
    pagesWithLinks([
      [_link(dest: _dest), _link(annotation: PdfAnnotation(content: 'kept'))],
    ]);

    final annotations = await capability.annotations;

    expect(annotations.single.id, '1-1');
  });

  test('loads the links once and serves the cache after that', () async {
    pagesWithLinks([
      [_link(annotation: PdfAnnotation())],
    ]);

    final first = await capability.annotations;
    final second = await capability.annotations;

    expect(second, same(first));
    final page = controller.document.pages.single;
    verify(page.loadLinks).called(1);
  });

  group('goto', () {
    test('jumps to the destination of an annotated link', () async {
      pagesWithLinks([
        [_link(annotation: PdfAnnotation(), dest: _dest)],
      ]);
      final annotation = (await capability.annotations).single;

      capability.goto(annotation);

      verify(() => controller.goToDest(_dest)).called(1);
    });

    test('does nothing for an annotation without a destination', () async {
      pagesWithLinks([
        [_link(annotation: PdfAnnotation())],
      ]);
      final annotation = (await capability.annotations).single;

      capability.goto(annotation);

      verifyNever(() => controller.goToDest(any()));
    });
  });
}

MockPdfPage _page(int pageNumber, List<PdfLink> links) {
  final page = MockPdfPage();
  when(() => page.pageNumber).thenReturn(pageNumber);
  when(page.loadLinks).thenAnswer((_) async => links);
  return page;
}
