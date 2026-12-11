import 'dart:io';

import 'package:velin/core/result/result.dart';

/// Renders one page of a document to an image file.
///
/// Implemented in `engine/rendering`; services depend on this contract so
/// they never import an engine directly.
abstract interface class PageImageRenderer {
  /// Renders [page] (1-based) of [document] as a PNG [width] pixels wide into
  /// [output], keeping the page's aspect ratio.
  Future<Result<File>> render({
    required File document,
    required int page,
    required File output,
    required int width,
  });
}
