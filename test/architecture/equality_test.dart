import 'package:flutter_test/flutter_test.dart';

import 'source_scanner.dart';

final _handWrittenEquality = RegExp(r'\boperator\s*==\s*\(');

/// Value equality goes through `equatable` props, so a field added to a class
/// cannot be forgotten in `==` or `hashCode`.
void main() {
  test('no hand-written operator ==; use Equatable props', () {
    final found = [
      for (final file in scanLib())
        if (_handWrittenEquality.hasMatch(file.source)) file.path,
    ];

    expectNoNewViolations(
      found: found,
      allowed: const {},
      rule: 'hand-written operator == (extend Equatable instead)',
    );
  });
}
