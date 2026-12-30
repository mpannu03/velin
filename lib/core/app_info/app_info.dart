import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Version information about the running build.
class AppInfo {
  const AppInfo({
    required this.version,
    required this.buildNumber,
    this.commit = '',
  });

  static const unknown = AppInfo(version: 'unknown', buildNumber: '');

  /// Reads the version from the platform. Never throws: an unknown version
  /// must not stop the app from starting.
  ///
  /// [commit] is set by release builds with `--dart-define=VELIN_COMMIT=<sha>`
  /// (`publish.yml`).
  static Future<AppInfo> load({
    String commit = const String.fromEnvironment('VELIN_COMMIT'),
  }) async {
    try {
      final info = await PackageInfo.fromPlatform();
      return AppInfo(
        version: info.version,
        buildNumber: info.buildNumber,
        commit: commit,
      );
    } on Object catch (error, stackTrace) {
      Logger('velin.app_info')
          .warning('Could not read the app version', error, stackTrace);
      return AppInfo(
        version: unknown.version,
        buildNumber: unknown.buildNumber,
        commit: commit,
      );
    }
  }

  static const _shortCommitLength = 7;

  /// `pubspec.yaml` version without the build number, e.g. `0.5.0`.
  final String version;

  final String buildNumber;

  /// Git commit the app was built from; empty in local builds.
  final String commit;

  /// e.g. `0.5.0 (1, 56377ba)`, or `0.5.0 (1)` without a commit.
  String get displayVersion {
    final shortCommit = commit.length > _shortCommitLength
        ? commit.substring(0, _shortCommitLength)
        : commit;
    final details = [
      buildNumber,
      shortCommit,
    ].where((part) => part.isNotEmpty).join(', ');

    return details.isEmpty ? version : '$version ($details)';
  }
}
