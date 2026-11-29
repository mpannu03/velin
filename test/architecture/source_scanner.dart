import 'dart:io';

import 'package:path/path.dart' as p;

/// A Dart file under `lib/` and the `lib/`-relative files it imports.
class SourceFile {
  SourceFile({
    required this.path,
    required this.lineCount,
    required this.localImports,
    required this.packageImports,
    required this.source,
  });

  /// Path relative to the package root, with `/` separators
  /// (`lib/features/home/home.dart`).
  final String path;

  final int lineCount;

  /// Imports and exports of this package's files, as package-root paths.
  final List<String> localImports;

  /// Imports of other packages (`package:flutter_bloc/flutter_bloc.dart`).
  final List<String> packageImports;

  final String source;

  /// Top-level folder under `lib/` (`features`, `core`, ...), or the file
  /// name for files directly in `lib/` (`main.dart`).
  String get layer => path.split('/')[1];
}

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Reads every hand-written Dart file under `lib/`.
///
/// Generated code (`*.g.dart`, `lib/l10n/`) is skipped: it is not ours to
/// structure.
List<SourceFile> scanLib() {
  final files = <SourceFile>[];
  final entities = Directory('lib').listSync(recursive: true);

  for (final entity in entities) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;

    final path = p.posix.joinAll(p.split(entity.path));
    if (path.endsWith('.g.dart') || path.startsWith('lib/l10n/')) continue;

    final source = entity.readAsStringSync();
    final localImports = <String>[];
    final packageImports = <String>[];

    for (final match in _directive.allMatches(source)) {
      final uri = match.group(1)!;
      if (uri.startsWith('package:velin/')) {
        localImports.add('lib/${uri.substring('package:velin/'.length)}');
      } else if (uri.startsWith('package:')) {
        packageImports.add(uri);
      } else if (!uri.startsWith('dart:')) {
        localImports.add(
          p.posix.normalize(p.posix.join(p.posix.dirname(path), uri)),
        );
      }
    }

    files.add(
      SourceFile(
        path: path,
        lineCount: '\n'.allMatches(source).length,
        localImports: localImports,
        packageImports: packageImports,
        source: source,
      ),
    );
  }

  files.sort((a, b) => a.path.compareTo(b.path));
  return files;
}

/// Fails with every new violation, and with every allow-listed one that is
/// fixed, so the allow-list can only shrink.
void expectNoNewViolations({
  required Iterable<String> found,
  required Set<String> allowed,
  required String rule,
}) {
  final foundSet = found.toSet();
  final added = foundSet.difference(allowed).toList()..sort();
  final fixed = allowed.difference(foundSet).toList()..sort();

  final problems = [
    if (added.isNotEmpty)
      _section(
        'New violations of "$rule". Fix the code (see AGENTS.md):',
        added,
      ),
    if (fixed.isNotEmpty)
      _section('Fixed, so remove these from the allow-list of "$rule":', fixed),
  ];

  if (problems.isNotEmpty) {
    throw StateError(problems.join('\n\n'));
  }
}

String _section(String title, List<String> items) =>
    [title, ...items.map((v) => '  $v')].join('\n');
