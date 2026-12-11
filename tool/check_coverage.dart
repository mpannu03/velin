import 'dart:io';

/// Fails when unit-test line coverage drops below the committed floor.
///
/// Run after `flutter test --coverage`:
///
///     dart tool/check_coverage.dart
///
/// The floor lives in `tool/coverage_floor.txt`. Raise it in the same pull
/// request when coverage goes up; never lower it.
void main() {
  final lcov = File('coverage/lcov.info');
  if (!lcov.existsSync()) {
    stderr.writeln('No coverage/lcov.info. Run: flutter test --coverage');
    exitCode = 1;
    return;
  }

  final floor = double.parse(
    File('tool/coverage_floor.txt').readAsStringSync().trim(),
  );
  final coverage = lineCoverage(lcov.readAsStringSync());
  final shown = coverage.toStringAsFixed(2);

  if (coverage < floor) {
    stderr.writeln(
      'Line coverage $shown% is below the floor of $floor% '
      '(tool/coverage_floor.txt). Add tests for the code you changed.',
    );
    exitCode = 1;
    return;
  }

  stdout.writeln('Line coverage $shown% (floor $floor%).');
  if (coverage >= floor + 0.5) {
    stdout.writeln(
      'Coverage is well above the floor: raise tool/coverage_floor.txt to '
      'about ${(coverage - 0.05).toStringAsFixed(1)}, using the figure from '
      "CI's Checks job (local runs measure slightly higher).",
    );
  }
}

/// Percentage of instrumented lines hit in an lcov report, skipping
/// generated code (the same files Codecov ignores).
double lineCoverage(String lcov) {
  var found = 0;
  var hit = 0;
  var skip = false;

  for (final line in lcov.split('\n')) {
    if (line.startsWith('SF:')) {
      final path = line.substring(3).replaceAll(r'\', '/');
      skip = path.contains('lib/l10n/') || path.endsWith('.g.dart');
    } else if (skip) {
      continue;
    } else if (line.startsWith('LF:')) {
      found += int.parse(line.substring(3).trim());
    } else if (line.startsWith('LH:')) {
      hit += int.parse(line.substring(3).trim());
    }
  }

  return found == 0 ? 100 : hit * 100 / found;
}
