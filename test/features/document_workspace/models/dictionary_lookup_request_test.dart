import 'package:flutter_test/flutter_test.dart';
import 'package:velin/features/document_workspace/models/models.dart';

void main() {
  test('the same text selected again is a different request', () {
    const first = DictionaryLookupRequest(id: 1, text: 'ledger');

    expect(first, const DictionaryLookupRequest(id: 1, text: 'ledger'));
    expect(first, isNot(const DictionaryLookupRequest(id: 2, text: 'ledger')));
  });
}
