import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:velin/core/file/safe_file_writer.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/data/settings/settings_json.dart';

final _log = Logger('velin.settings');

/// Keeps the settings in `<base>/settings.json`.
class FileSettingsRepository implements SettingsRepository {
  FileSettingsRepository._(this._baseDirectory, this._json)
    : _current = settingsFromJson(_json);

  /// Reads the stored settings. Never fails: without a readable file the
  /// app starts with the defaults.
  ///
  /// [baseDirectory] defaults to the app's support directory.
  static Future<FileSettingsRepository> load({
    Future<Directory> Function() baseDirectory = getApplicationSupportDirectory,
  }) async {
    return FileSettingsRepository._(baseDirectory, await _read(baseDirectory));
  }

  final Future<Directory> Function() _baseDirectory;
  final _changes = StreamController<AppSettings>.broadcast();

  /// The file's content, including what this version does not know.
  Map<String, Object?> _json;
  AppSettings _current;

  /// The last write; the next one waits for it, so the newest settings are
  /// always the ones left in the file.
  Future<void> _lastWrite = Future.value();

  @override
  AppSettings get current => _current;

  @override
  Stream<AppSettings> get changes => _changes.stream;

  @override
  Future<Result<void>> save(AppSettings settings) {
    if (settings != _current) {
      _json = settingsToJson(settings, json: _json);
      _current = settings;
      _changes.add(settings);
    }

    final content = const JsonEncoder.withIndent('  ').convert(_json);
    final write = _lastWrite.then(
      (_) => Result.guard<void>(() async {
        await writeAtomically(
          await _fileIn(_baseDirectory),
          (temporary) => temporary.writeAsString(content, flush: true),
        );
      }),
    );
    _lastWrite = write;
    return write;
  }

  Future<void> dispose() => _changes.close();

  static Future<File> _fileIn(Future<Directory> Function() base) async =>
      File(p.join((await base()).path, 'settings.json'));

  static Future<Map<String, Object?>> _read(
    Future<Directory> Function() base,
  ) async {
    try {
      final file = await _fileIn(base);
      if (!file.existsSync()) return const {};

      if (jsonDecode(await file.readAsString())
          case final Map<String, Object?> json) {
        return json;
      }
      _log.warning('${file.path} does not hold settings; using the defaults');
    } on Object catch (error, stackTrace) {
      _log.warning(
        'Could not read the settings; using the defaults',
        error,
        stackTrace,
      );
    }
    return const {};
  }
}
