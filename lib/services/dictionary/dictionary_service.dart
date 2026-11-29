import 'package:velin/core/result/result.dart';

import 'package:velin/services/dictionary/dictionary.dart';

abstract interface class DictionaryService {
  Future<Result<DictionaryEntry>> lookup(String word);
}
