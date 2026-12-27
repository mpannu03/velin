import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:velin/core/result/result.dart';
import 'package:velin/data/recent/thumbnail/file_thumbnail_repository.dart';

void main() {
  late Directory root;
  late FileThumbnailRepository repository;

  File png(String name, List<int> bytes) =>
      File(p.join(root.path, name))..writeAsBytesSync(bytes);

  File? stored(Result<File?> result) => (result as Success<File?>).data;

  setUp(() {
    root = Directory.systemTemp.createTempSync('velin_thumbnails_');
    repository = FileThumbnailRepository(baseDirectory: () async => root);
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('get is null before a thumbnail is saved', () async {
    expect(stored(await repository.get('/docs/a.pdf')), isNull);
  });

  test('save copies the image into the thumbnails folder', () async {
    final source = png('render.png', [1, 2, 3]);

    await repository.save('/docs/a.pdf', source);

    final file = stored(await repository.get('/docs/a.pdf'))!;
    expect(p.dirname(file.path), p.join(root.path, 'thumbnails'));
    expect(file.readAsBytesSync(), [1, 2, 3]);
    expect(source.existsSync(), isTrue, reason: 'the source is copied');
  });

  test('clear deletes every thumbnail, and new ones can be saved', () async {
    await repository.save('/docs/a.pdf', png('a.png', [1]));
    await repository.save('/docs/b.pdf', png('b.png', [2]));

    await repository.clear();
    await repository.clear();

    expect(Directory(p.join(root.path, 'thumbnails')).listSync(), isEmpty);
    await repository.save('/docs/a.pdf', png('a.png', [3]));
    expect(stored(await repository.get('/docs/a.pdf')), isNotNull);
  });

  test('each document gets its own file', () async {
    await repository.save('/docs/a.pdf', png('a.png', [1]));
    await repository.save('/docs/b.pdf', png('b.png', [2]));

    final a = stored(await repository.get('/docs/a.pdf'))!;
    final b = stored(await repository.get('/docs/b.pdf'))!;
    expect(a.path, isNot(b.path));
    expect(b.readAsBytesSync(), [2]);
  });

  test('saving the stored file onto itself keeps it', () async {
    await repository.save('/docs/a.pdf', png('a.png', [1]));
    final file = stored(await repository.get('/docs/a.pdf'))!;

    await repository.save('/docs/a.pdf', file);

    expect(file.readAsBytesSync(), [1]);
  });

  test(
    'remove deletes the thumbnail, and is quiet when there is none',
    () async {
      await repository.save('/docs/a.pdf', png('a.png', [1]));

      await repository.remove('/docs/a.pdf');
      await repository.remove('/docs/a.pdf');

      expect(stored(await repository.get('/docs/a.pdf')), isNull);
    },
  );
}
