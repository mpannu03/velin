import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:velin/core/document/document.dart';
import 'package:velin/core/recent/recent.dart';

/// A public-domain book with a cover drawn for the README images.
class SampleBook {
  SampleBook(
    this.title,
    this.author, {
    required this.pages,
    required this.current,
    required this.daysAgo,
    required this.ground,
    required this.ink,
    required this.motif,
  });

  final String title;
  final String author;
  final int pages;
  final int current;
  final int daysAgo;
  final Color ground;
  final Color ink;
  final void Function(Canvas canvas, Paint paint) motif;

  String get path => 'C:/Users/Ada/Documents/Books/$title.pdf';

  late final document = Document(path: path, type: DocumentType.pdf);

  RecentDocument get recent => RecentDocument(
    path: path,
    pageCount: pages,
    currentPage: current,
    // Old enough to show as a date instead of "days ago".
    lastOpenedAt: DateTime(2026, 9, 28).subtract(Duration(days: daysAgo)),
    documentType: DocumentType.pdf,
  );
}

const coverSize = Size(480, 643);

final List<SampleBook> sampleBooks = [
  SampleBook(
    'Pride and Prejudice',
    'Jane Austen',
    pages: 392,
    current: 7,
    daysAgo: 12,
    ground: const Color(0xFFF2B8A2),
    ink: const Color(0xFF5B1A2E),
    motif: _arches,
  ),
  SampleBook(
    'The Time Machine',
    'H. G. Wells',
    pages: 118,
    current: 73,
    daysAgo: 0,
    ground: const Color(0xFF12343B),
    ink: const Color(0xFFE8C07D),
    motif: _rings,
  ),
  SampleBook(
    'Frankenstein',
    'Mary Shelley',
    pages: 280,
    current: 41,
    daysAgo: 2,
    ground: const Color(0xFFD9E4DD),
    ink: const Color(0xFF23395B),
    motif: _peaks,
  ),
  SampleBook(
    'Walden',
    'Henry David Thoreau',
    pages: 352,
    current: 352,
    daysAgo: 5,
    ground: const Color(0xFF3F6B4F),
    ink: const Color(0xFFF4EBD0),
    motif: _ripples,
  ),
  SampleBook(
    'Dracula',
    'Bram Stoker',
    pages: 418,
    current: 260,
    daysAgo: 9,
    ground: const Color(0xFF7D1D2B),
    ink: const Color(0xFFF6D9C9),
    motif: _nightfall,
  ),
];

void _arches(Canvas canvas, Paint paint) {
  for (var i = 0; i < 6; i++) {
    final width = 360.0 - i * 60;
    canvas.drawPath(
      Path()
        ..moveTo(240 - width / 2, 580)
        ..lineTo(240 - width / 2, 440)
        ..arcToPoint(
          Offset(240 + width / 2, 440),
          radius: Radius.circular(width / 2),
        )
        ..lineTo(240 + width / 2, 580),
      paint,
    );
  }
}

void _rings(Canvas canvas, Paint paint) {
  for (var i = 1; i <= 7; i++) {
    canvas.drawCircle(const Offset(240, 420), i * 23, paint);
  }
  canvas
    ..drawLine(const Offset(240, 420), const Offset(240, 290), paint)
    ..drawLine(const Offset(240, 420), const Offset(330, 466), paint);
}

void _peaks(Canvas canvas, Paint paint) {
  for (var i = 0; i < 6; i++) {
    final y = i * 34.0;
    canvas.drawPath(
      Path()
        ..moveTo(50, 470 + y / 2)
        ..lineTo(170, 310 + y)
        ..lineTo(240, 400 + y / 1.5)
        ..lineTo(320, 270 + y)
        ..lineTo(430, 470 + y / 2),
      paint,
    );
  }
}

void _nightfall(Canvas canvas, Paint paint) {
  canvas.drawCircle(const Offset(240, 370), 84, Paint()..color = paint.color);
  for (var i = 0; i < 7; i++) {
    final y = 400 + i * 24.0;
    final reach = 60 + i * 22.0;
    canvas.drawLine(Offset(240 - reach, y), Offset(240 + reach, y), paint);
  }
}

void _ripples(Canvas canvas, Paint paint) {
  for (var i = 0; i < 8; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(240, 440),
        width: 60.0 + i * 46,
        height: 18.0 + i * 32,
      ),
      paint,
    );
  }
}

/// Draws every cover into [directory] and returns the files by book path.
Future<Map<String, File>> drawCovers(Directory directory) async => {
  for (final (index, book) in sampleBooks.indexed)
    book.path: await _drawCover(
      book,
      File(p.join(directory.path, 'cover_$index.png')),
    ),
};

Future<File> _drawCover(SampleBook book, File file) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Offset.zero & coverSize, Paint()..color = book.ground);

  book.motif(
    canvas,
    Paint()
      ..color = book.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5,
  );

  void write(String text, double y, double size, FontWeight weight) {
    TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: size,
            height: 1.1,
            fontWeight: weight,
            color: book.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout(maxWidth: coverSize.width - 96)
      ..paint(canvas, Offset(48, y))
      ..dispose();
  }

  write(book.title, 52, 54, FontWeight.w700);
  write(book.author, 196, 24, FontWeight.w400);

  final image = await recorder.endRecording().toImage(
    coverSize.width.toInt(),
    coverSize.height.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  return file;
}

/// A page of the open book, standing in for the PDF viewer (which needs
/// pdfium), with one word selected.
class SamplePage extends StatelessWidget {
  const SamplePage({super.key});

  static const _text =
      'It is a truth universally acknowledged, that a single man '
      'in possession of a good fortune, must be in want of a '
      'wife.\n'
      'However little known the feelings or views of such a man '
      'may be on his first entering a neighbourhood, this truth '
      'is so well fixed in the minds of the surrounding families, '
      'that he is considered as the rightful property of some one '
      'or other of their daughters.\n'
      '“My dear Mr. Bennet,” said his lady to him one day, “have '
      'you heard that Netherfield Park is let at last?”\n'
      'Mr. Bennet replied that he had not.\n'
      '“But it is,” returned she; “for Mrs. Long has just been '
      'here, and she told me all about it.”\n'
      'Mr. Bennet made no answer.\n'
      '“Do not you want to know who has taken it?” cried his wife '
      'impatiently.\n'
      '“You want to tell me, and I have no objection to hearing '
      'it.”\n'
      'This was invitation enough.\n'
      '“Why, my dear, you must know, Mrs. Long says that '
      'Netherfield is taken by a young man of large fortune from '
      'the north of England.”';
  static final List<String> _paragraphs = _text.split('\n');
  static const _selected = 'acknowledged';

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: 'Georgia',
      fontSize: 17,
      height: 1.62,
      color: Color(0xFF1B1B1F),
    );

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Center(
        child: Container(
          width: 640,
          height: 900,
          margin: const EdgeInsets.only(top: 24),
          padding: const EdgeInsets.fromLTRB(76, 64, 76, 0),
          color: const Color(0xFFFFFFFF),
          child: DefaultTextStyle(
            style: style,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Chapter I',
                  textAlign: TextAlign.center,
                  style: style.copyWith(fontSize: 26, height: 1),
                ),
                const SizedBox(height: 32),
                for (final paragraph in _paragraphs)
                  Text.rich(
                    TextSpan(children: [..._spans(paragraph)]),
                    textAlign: TextAlign.justify,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Iterable<InlineSpan> _spans(String paragraph) sync* {
    final start = paragraph.indexOf(_selected);
    if (start < 0) {
      yield const WidgetSpan(child: SizedBox(width: 24));
      yield TextSpan(text: paragraph);
      return;
    }
    yield TextSpan(text: paragraph.substring(0, start));
    yield const TextSpan(
      text: _selected,
      style: TextStyle(backgroundColor: Color(0x593B5BDB)),
    );
    yield TextSpan(text: paragraph.substring(start + _selected.length));
  }
}
