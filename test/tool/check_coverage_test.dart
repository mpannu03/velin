import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_coverage.dart';

void main() {
  group('lineCoverage', () {
    test('sums lines found and hit across files', () {
      const lcov = '''
SF:lib/a.dart
DA:1,1
LF:10
LH:5
end_of_record
SF:lib/b.dart
LF:30
LH:25
end_of_record
''';

      expect(lineCoverage(lcov), 75);
    });

    test('skips generated localization and .g.dart files', () {
      const lcov = r'''
SF:lib/a.dart
LF:4
LH:4
end_of_record
SF:lib\l10n\app_localizations_en.dart
LF:100
LH:0
end_of_record
SF:lib/data/recent/drift/recent_database.g.dart
LF:50
LH:0
end_of_record
''';

      expect(lineCoverage(lcov), 100);
    });

    test('treats an empty report as fully covered', () {
      expect(lineCoverage(''), 100);
    });
  });
}
