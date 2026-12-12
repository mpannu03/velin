import 'dart:io';

/// The file to compress and how hard to try.
class CompressPdfInput {
  const CompressPdfInput({required this.file, this.compressionLevel = 75})
    : assert(
        compressionLevel >= 0 && compressionLevel <= 100,
        'compressionLevel must be 0-100',
      );

  final File file;
  final int compressionLevel;
}
