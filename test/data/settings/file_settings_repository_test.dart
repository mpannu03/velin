import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/data/settings/settings.dart';

void main() {
  late Directory directory;
  late File file;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('velin_settings_');
    file = File(p.join(directory.path, 'settings.json'));
  });

  tearDown(() => directory.deleteSync(recursive: true));

  Future<FileSettingsRepository> load() async {
    final repository = await FileSettingsRepository.load(
      baseDirectory: () async => directory,
    );
    addTearDown(repository.dispose);
    return repository;
  }

  const dark = AppSettings(theme: ThemePreference.dark);

  test('starts with the defaults and writes nothing by itself', () async {
    final repository = await load();

    expect(repository.current, const AppSettings());
    expect(file.existsSync(), isFalse);
  });

  test('saved settings are there after a restart', () async {
    final saved = await (await load()).save(dark);

    expect(saved, isA<Success<void>>());
    expect((await load()).current, dark);
  });

  for (final (name, content) in [
    ('broken JSON', '{"theme": '),
    ('something else than settings', '[1, 2]'),
  ]) {
    test('a file with $name gives the defaults and can be saved', () async {
      file.writeAsStringSync(content);

      final repository = await load();
      expect(repository.current, const AppSettings());

      await repository.save(dark);
      expect((await load()).current, dark);
    });
  }

  test('starts with the defaults when there is no settings folder', () async {
    final repository = await FileSettingsRepository.load(
      baseDirectory: () => throw const FileSystemException('no folder'),
    );
    addTearDown(repository.dispose);

    expect(repository.current, const AppSettings());
  });

  test('announces a change once, and not one that changes nothing', () async {
    final repository = await load();
    final announced = <AppSettings>[];
    repository.changes.listen(announced.add);

    await repository.save(dark);
    await repository.save(dark);

    expect(announced, [dark]);
  });

  test('of several quick changes the last one is stored', () async {
    final repository = await load();

    await Future.wait([
      for (final theme in [...ThemePreference.values, ThemePreference.light])
        repository.save(AppSettings(theme: theme)),
    ]);

    expect(jsonDecode(file.readAsStringSync()), containsPair('theme', 'light'));
  });

  test('a change that cannot be stored still applies', () async {
    final repository = await load();
    // A folder in the file's place cannot be replaced by it.
    Directory(p.join(file.path, 'in the way')).createSync(recursive: true);

    final saved = await repository.save(dark);

    expect(saved, isA<Failure<void>>());
    expect(repository.current, dark);
  });
}
