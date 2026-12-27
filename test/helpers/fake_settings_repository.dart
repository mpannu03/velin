import 'dart:async';

import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/settings.dart';

/// Settings kept in memory. [saveResult] is what every save reports.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.current = const AppSettings()]);

  final _changes = StreamController<AppSettings>.broadcast(sync: true);

  @override
  AppSettings current;

  Result<void> saveResult = const Success(null);

  @override
  Stream<AppSettings> get changes => _changes.stream;

  @override
  Future<Result<void>> save(AppSettings settings) async {
    current = settings;
    _changes.add(settings);
    return saveResult;
  }
}
