import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:velin/core/app_info/app_info.dart';

void main() {
  const commit = '56377ba0123456789abcdef0123456789abcdef0';

  group('load', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    // Must run first: PackageInfo caches the values once they are read.
    test('keeps the commit when the version cannot be read', () async {
      final info = await AppInfo.load(commit: commit);

      expect(info.displayVersion, 'unknown (56377ba)');
    });

    test('reads the version and keeps the commit', () async {
      PackageInfo.setMockInitialValues(
        appName: 'velin',
        packageName: 'velin',
        version: '1.2.3',
        buildNumber: '4',
        buildSignature: '',
      );

      final info = await AppInfo.load(commit: commit);

      expect(info.version, '1.2.3');
      expect(info.buildNumber, '4');
      expect(info.commit, commit);
    });
  });

  group('displayVersion', () {
    String display({String buildNumber = '', String commit = ''}) => AppInfo(
      version: '1.2.3',
      buildNumber: buildNumber,
      commit: commit,
    ).displayVersion;

    test('shows the build number and the short commit', () {
      expect(display(buildNumber: '4', commit: commit), '1.2.3 (4, 56377ba)');
    });

    test('leaves out what is missing', () {
      expect(display(buildNumber: '4'), '1.2.3 (4)');
      expect(display(commit: commit), '1.2.3 (56377ba)');
      expect(display(), '1.2.3');
    });

    test('accepts a commit that is already short', () {
      expect(display(commit: '563'), '1.2.3 (563)');
    });
  });
}
