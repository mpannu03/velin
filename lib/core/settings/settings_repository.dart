import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/app_settings.dart';

/// Holds the user's [AppSettings].
///
/// They are loaded once, before the app is drawn, so reading [current]
/// never waits.
abstract interface class SettingsRepository {
  AppSettings get current;

  /// The settings after each change; does not repeat [current] on listen.
  Stream<AppSettings> get changes;

  /// Applies [settings] at once, then stores them. On a failure they still
  /// apply until Velin is closed.
  Future<Result<void>> save(AppSettings settings);
}
