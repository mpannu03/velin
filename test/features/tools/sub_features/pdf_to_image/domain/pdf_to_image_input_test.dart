import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/domain/domain.dart';

void main() {
  test('the engine accepts 72, 150, 300 and 600 DPI', () {
    expect(PdfToImageInput.supportedDpi, [72, 150, 300, 600]);
  });

  test('each image format has its file extension', () {
    expect(PdfImageFormat.png.extension, 'png');
    expect(PdfImageFormat.jpeg.extension, 'jpg');
    expect(PdfImageFormat.webp.extension, 'webp');
  });
}
