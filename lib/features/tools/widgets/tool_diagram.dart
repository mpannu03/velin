import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/registry/tool_definition.dart';

/// A small drawing of what a tool does: the pages before, an arrow, and the
/// result in blue.
class ToolDiagram extends StatelessWidget {
  const ToolDiagram({required this.tool, super.key});

  final ToolId tool;

  static const size = Size(132, 60);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return CustomPaint(
      size: size,
      painter: _ToolDiagramPainter(
        tool: tool,
        paper: colors.surface,
        ink: colors.onSurfaceVariant,
        result: colors.primary,
        resultPaper: colors.primaryContainer,
      ),
    );
  }
}

/// Drawn on a 132 × 60 grid, so the numbers below are positions on it.
class _ToolDiagramPainter extends CustomPainter {
  const _ToolDiagramPainter({
    required this.tool,
    required this.paper,
    required this.ink,
    required this.result,
    required this.resultPaper,
  });

  final ToolId tool;
  final Color paper;
  final Color ink;
  final Color result;
  final Color resultPaper;

  static const _stroke = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(
      size.width / ToolDiagram.size.width,
      size.height / ToolDiagram.size.height,
    );

    _arrow(canvas);
    switch (tool) {
      case ToolId.mergePdf:
        _page(canvas, 6, 5);
        _page(canvas, 26, 21, isResult: true);
        _page(canvas, 86, 8);
        _page(canvas, 92, 14, width: 30, height: 40, isResult: true);
        _textLines(canvas, 100, 24, 4);
      case ToolId.splitPdf:
        _page(canvas, 14, 10, width: 32, height: 40);
        for (var x = 8.0; x < 52; x += 6) {
          _line(canvas, Offset(x, 30), Offset(x + 3, 30), result);
        }
        _page(canvas, 86, 4, width: 32, height: 22, isResult: true);
        _page(canvas, 86, 34, width: 32, height: 22, isResult: true);
      case ToolId.extractPdf:
        _page(canvas, 4, 13);
        _page(canvas, 16, 13);
        _page(canvas, 28, 13);
        _page(canvas, 92, 10, width: 30, height: 40, isResult: true);
        _textLines(canvas, 100, 20, 4);
      case ToolId.rotatePdf:
        _page(canvas, 14, 8, width: 32, height: 44);
        _textLines(canvas, 22, 20, 3);
        _page(canvas, 84, 14, width: 44, height: 32, isResult: true);
        for (final x in const [96.0, 102.0, 108.0]) {
          _line(canvas, Offset(x, 22), Offset(x, 38), ink);
        }
      case ToolId.compressPdf:
        _page(canvas, 12, 4, width: 38, height: 52);
        _textLines(canvas, 20, 16, 5, width: 22);
        _page(canvas, 94, 17, width: 20, height: 27, isResult: true);
        _textLines(canvas, 99, 25, 2, width: 10);
      case ToolId.watermark:
        _textPage(canvas, 14);
        _textPage(canvas, 88);
        _line(
          canvas,
          const Offset(92, 44),
          const Offset(116, 16),
          result.withValues(alpha: 0.55),
          width: 5,
        );
      case ToolId.pdfToImage:
        _textPage(canvas, 14);
        _picture(canvas, 84, isResult: true);
      case ToolId.imageToPdf:
        _picture(canvas, 8);
        _textPage(canvas, 90, isResult: true);
      case ToolId.protectPdf:
        _textPage(canvas, 14);
        _page(canvas, 88, 8, width: 32, height: 44, isResult: true);
        _lock(canvas, 96);
      case ToolId.unlockPdf:
        _page(canvas, 14, 8, width: 32, height: 44);
        _lock(canvas, 22);
        _textPage(canvas, 88, isResult: true);
    }
  }

  void _page(
    Canvas canvas,
    double x,
    double y, {
    double width = 26,
    double height = 34,
    bool isResult = false,
  }) {
    final page = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, width, height),
      const Radius.circular(2),
    );
    canvas
      ..drawRRect(page, Paint()..color = isResult ? resultPaper : paper)
      ..drawRRect(page, _outline(isResult ? result : ink));
  }

  /// A full page of text at [x].
  void _textPage(Canvas canvas, double x, {bool isResult = false}) {
    _page(canvas, x, 8, width: 32, height: 44, isResult: isResult);
    _textLines(canvas, x + 8, 18, 5);
  }

  void _textLines(
    Canvas canvas,
    double x,
    double y,
    int count, {
    double width = 14,
  }) {
    for (var i = 0; i < count; i++) {
      _line(canvas, Offset(x, y + i * 6), Offset(x + width, y + i * 6), ink);
    }
  }

  /// A picture of hills under a sun at [x].
  void _picture(Canvas canvas, double x, {bool isResult = false}) {
    final color = isResult ? result : ink;
    _page(canvas, x, 12, width: 44, height: 36, isResult: isResult);
    canvas
      ..drawPath(
        Path()
          ..moveTo(x + 2, 44)
          ..relativeLineTo(13, -14)
          ..relativeLineTo(9, 9)
          ..relativeLineTo(6, -6)
          ..relativeLineTo(12, 11),
        _outline(color),
      )
      ..drawCircle(Offset(x + 32, 22), 3, Paint()..color = color);
  }

  void _lock(Canvas canvas, double x) {
    const top = 28.0;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top, 16, 12),
          const Radius.circular(2),
        ),
        Paint()..color = result,
      )
      ..drawPath(
        Path()
          ..moveTo(x + 4, top)
          ..relativeLineTo(0, -4)
          ..relativeArcToPoint(
            const Offset(8, 0),
            radius: const Radius.circular(4),
          )
          ..relativeLineTo(0, 4),
        _outline(result, width: 2),
      );
  }

  void _arrow(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(61, 30)
        ..relativeLineTo(14, 0)
        ..moveTo(70, 25)
        ..relativeLineTo(5, 5)
        ..relativeLineTo(-5, 5),
      _outline(ink)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _line(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color, {
    double width = _stroke,
  }) => canvas.drawLine(from, to, _outline(color, width: width));

  Paint _outline(Color color, {double width = _stroke}) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  @override
  bool shouldRepaint(_ToolDiagramPainter oldDelegate) =>
      tool != oldDelegate.tool ||
      paper != oldDelegate.paper ||
      ink != oldDelegate.ink ||
      result != oldDelegate.result ||
      resultPaper != oldDelegate.resultPaper;
}
