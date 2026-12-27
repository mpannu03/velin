import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:velin/core/recent/thumbnail_repository.dart';
import 'package:velin/core/result/result.dart';

/// Stores one PNG per document under `<base>/thumbnails`, named by a hash of
/// the document's path.
class FileThumbnailRepository implements ThumbnailRepository {
  /// [baseDirectory] defaults to the app's support directory.
  FileThumbnailRepository({Future<Directory> Function()? baseDirectory})
    : _baseDirectory = baseDirectory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _baseDirectory;
  Directory? _directory;

  Future<Directory> _getDirectory() async {
    return _directory ??= Directory(
      p.join((await _baseDirectory()).path, 'thumbnails'),
    )..createSync(recursive: true);
  }

  @override
  Future<Result<File?>> get(String path) {
    return Result.guard(() async {
      final file = await _fileFor(path);

      return file.existsSync() ? file : null;
    });
  }

  @override
  Future<void> save(String path, File thumbnail) async {
    final destination = await _fileFor(path);

    if (thumbnail.path == destination.path) {
      return;
    }

    await thumbnail.copy(destination.path);
  }

  @override
  Future<void> remove(String path) async {
    final file = await _fileFor(path);

    if (file.existsSync()) {
      await file.delete();
    }
  }

  @override
  Future<void> clear() async {
    final directory = await _getDirectory();

    await for (final entry in directory.list()) {
      if (entry is File) await entry.delete();
    }
  }

  Future<File> _fileFor(String path) async {
    final directory = await _getDirectory();
    final hash = sha256.convert(utf8.encode(path)).toString();

    return File(p.join(directory.path, '$hash.png'));
  }
}
