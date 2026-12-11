import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/copy_with/copy_with.dart';

void main() {
  group('copyNullable', () {
    test('keeps the current value when the parameter was left out', () {
      expect(copyNullable<String>(unset, 'current'), 'current');
      expect(copyNullable<String>(unset, null), isNull);
    });

    test('takes a passed value', () {
      expect(copyNullable<String>('new', 'current'), 'new');
    });

    test('takes a passed null, clearing the field', () {
      expect(copyNullable<String>(null, 'current'), isNull);
    });

    test('rejects a value of the wrong type', () {
      expect(
        () => copyNullable<String>(42, 'current'),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
