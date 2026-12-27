import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'source_scanner.dart';

/// Packages the project needs although no Dart file imports them. An entry
/// that is imported after all, or no longer declared, fails the test.
const _usedWithoutImport = {
  // Pins the intl version that flutter gen-l10n generates code for.
  'dependencies: flutter_localizations',
  // Command-line tools.
  'dev_dependencies: build_runner',
  'dev_dependencies: drift_dev',
  'dev_dependencies: flutter_launcher_icons',
};

/// Every package in pubspec.yaml is used, and in the right section. The
/// opposite, using a package that is not declared, is caught by the
/// `depend_on_referenced_packages` lint.
void main() {
  test('every declared package is used, in the right section', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final inApp = _packagesUsedIn(['lib']);
    final inDevelopment = {
      ..._packagesUsedIn(['test', 'integration_test', 'tool']),
      ..._packagesIn(File('analysis_options.yaml')),
    };

    final dependencies = declaredPackages(pubspec, 'dependencies');
    final devDependencies = declaredPackages(pubspec, 'dev_dependencies');
    // Guards against a pubspec layout the parser below does not understand.
    expect(dependencies, contains('flutter_bloc'));
    expect(devDependencies, contains('mocktail'));

    expectNoNewViolations(
      found: [
        // Used only by tests or tools: belongs in dev_dependencies.
        for (final name in dependencies.difference(inApp))
          'dependencies: $name',
        for (final name in devDependencies.difference(inDevelopment))
          'dev_dependencies: $name',
      ],
      allowed: _usedWithoutImport,
      rule:
          'declared packages are used (remove it or move it to the '
          'other section of pubspec.yaml)',
    );
  });

  test('declaredPackages reads only the top level of its section', () {
    const pubspec = '''
dependencies:
  # A comment.
  path: ^1.9.1

  flutter:
    sdk: flutter

dev_dependencies:
  mocktail: ^1.0.5
flutter:
  assets:
    - a.svg
''';

    expect(declaredPackages(pubspec, 'dependencies'), {'path', 'flutter'});
    expect(declaredPackages(pubspec, 'dev_dependencies'), {'mocktail'});
  });
}

/// Names of the packages listed under [section] of a [pubspec].
Set<String> declaredPackages(String pubspec, String section) {
  final names = <String>{};
  var inside = false;
  for (final line in pubspec.split('\n')) {
    if (RegExp(r'^\w').hasMatch(line)) inside = line.startsWith('$section:');
    final name = RegExp(r'^  (\w+):').firstMatch(line)?.group(1);
    if (inside && name != null) names.add(name);
  }
  return names;
}

/// Packages imported by the Dart files in [folders], generated ones included.
Set<String> _packagesUsedIn(List<String> folders) => {
  for (final folder in folders)
    for (final entity in Directory(folder).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart'))
        ..._packagesIn(entity),
};

final _packageUri = RegExp(
  r'''^(?:import|export|\s+if \(.*\)|\s*-)\s+['"]?package:(\w+)/''',
  multiLine: true,
);

/// Packages named by the imports of a Dart file, or by the includes of an
/// analysis options file.
Iterable<String> _packagesIn(File file) => _packageUri
    .allMatches(file.readAsStringSync())
    .map((match) => match.group(1)!);
