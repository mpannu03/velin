import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/error/app_failure.dart';
import 'package:velin/core/page_selection/page_selection_error.dart';

/// One instance of every [AppFailure] subclass. The exhaustive switch below
/// stops compiling when a new subclass is added, so it can't be forgotten.
final List<AppFailure> _allFailures = [
  const FileNotFoundFailure(),
  const FileAccessDeniedFailure(),
  const FileInUseFailure(),
  const DiskFullFailure(),
  const FileSystemFailure(),
  const OutputSameAsInputFailure(),
  const UnsupportedFileTypeFailure(),
  const PasswordRequiredFailure(),
  const WrongPasswordFailure(),
  const CorruptDocumentFailure(),
  const UnsupportedDocumentFeatureFailure(),
  const DocumentNotEncryptedFailure(),
  const InvalidImageFailure(),
  const InvalidPageSelectionFailure(EmptyPageSelectionError()),
  const NetworkFailure(),
  const ServerFailure(),
  const DictionaryEntryNotFoundFailure('word'),
  const CancelledFailure(),
  const UnexpectedFailure(),
];

int _index(AppFailure failure) => switch (failure) {
  FileNotFoundFailure() => 0,
  FileAccessDeniedFailure() => 1,
  FileInUseFailure() => 2,
  DiskFullFailure() => 3,
  FileSystemFailure() => 4,
  OutputSameAsInputFailure() => 5,
  UnsupportedFileTypeFailure() => 6,
  PasswordRequiredFailure() => 7,
  WrongPasswordFailure() => 8,
  CorruptDocumentFailure() => 9,
  UnsupportedDocumentFeatureFailure() => 10,
  DocumentNotEncryptedFailure() => 11,
  InvalidImageFailure() => 12,
  InvalidPageSelectionFailure() => 13,
  NetworkFailure() => 14,
  ServerFailure() => 15,
  DictionaryEntryNotFoundFailure() => 16,
  CancelledFailure() => 17,
  UnexpectedFailure() => 18,
};

void main() {
  group('AppFailure.code', () {
    test('the list covers every subclass once', () {
      expect(
        _allFailures.map(_index),
        List.generate(_allFailures.length, (i) => i),
      );
    });

    test('is UPPER_SNAKE', () {
      for (final failure in _allFailures) {
        expect(failure.code, matches(RegExp(r'^[A-Z][A-Z0-9]*(_[A-Z0-9]+)*$')));
      }
    });

    test('is unique', () {
      final codes = _allFailures.map((f) => f.code).toList();
      expect(codes.toSet(), hasLength(codes.length));
    });

    test('is the same for every instance of a type', () {
      expect(
        const FileNotFoundFailure(path: 'a').code,
        const FileNotFoundFailure(path: 'b', cause: 'x').code,
      );
    });
  });

  group('AppFailure.toString', () {
    test('includes the type and code', () {
      expect(const DiskFullFailure().toString(), 'DiskFullFailure [DISK_FULL]');
    });

    test('includes the cause when there is one', () {
      expect(
        const WrongPasswordFailure(cause: 'bad').toString(),
        'WrongPasswordFailure [WRONG_PASSWORD](bad)',
      );
    });
  });
}
