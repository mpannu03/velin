import 'package:flutter/foundation.dart' show objectRuntimeType;
import 'package:velin/core/page_selection/page_selection_error.dart';

/// Every way an operation in Velin can fail, as seen by the rest of the app.
///
/// Low-level exceptions (`FileSystemException`, pdfium errors, HTTP errors,
/// ...) are converted into one of these by `mapError` at the boundary where
/// they are caught. Blocs and widgets only ever deal with [AppFailure], and
/// because the class is sealed, a `switch` over it must handle every case: a
/// new failure type does not compile until it has a user-facing message.
///
/// Failures carry facts, not text. The message is chosen in the UI layer
/// (see `AppFailureMessage`) so it can be localized.
///
/// [AppFailure] implements [Exception] so engines may throw one directly when
/// they detect a condition themselves (e.g. an encrypted input).
sealed class AppFailure implements Exception {
  const AppFailure({this.cause, this.stackTrace});

  /// The original error, kept for logs. Never shown to the user.
  final Object? cause;

  final StackTrace? stackTrace;

  /// Stable UPPER_SNAKE identifier for logs and bug reports, e.g.
  /// `FILE_NOT_FOUND`. Never change or reuse a published code; every code is
  /// listed in CONTRIBUTING.md. Not user-facing text.
  String get code;

  /// `true` when this failure indicates a bug rather than a condition the
  /// user can understand or fix. Unexpected failures are logged as SEVERE.
  bool get isUnexpected => false;

  /// `true` when the user cancelled the operation; callers stay quiet.
  bool get isCancellation => false;

  @override
  String toString() {
    final type = '${objectRuntimeType(this, 'AppFailure')} [$code]';
    return cause == null ? type : '$type($cause)';
  }
}

// ---------------------------------------------------------------------------
// File system
// ---------------------------------------------------------------------------

final class FileNotFoundFailure extends AppFailure {
  const FileNotFoundFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'FILE_NOT_FOUND';
}

final class FileAccessDeniedFailure extends AppFailure {
  const FileAccessDeniedFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'FILE_ACCESS_DENIED';
}

/// Another program holds the file open (common on Windows when the PDF is
/// open in another viewer).
final class FileInUseFailure extends AppFailure {
  const FileInUseFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'FILE_IN_USE';
}

final class DiskFullFailure extends AppFailure {
  const DiskFullFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'DISK_FULL';
}

/// Any other read or write error.
final class FileSystemFailure extends AppFailure {
  const FileSystemFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'FILE_SYSTEM_ERROR';
}

/// The output would overwrite the input, which would destroy the source.
final class OutputSameAsInputFailure extends AppFailure {
  const OutputSameAsInputFailure({super.cause, super.stackTrace});

  @override
  String get code => 'OUTPUT_SAME_AS_INPUT';
}

// ---------------------------------------------------------------------------
// Documents
// ---------------------------------------------------------------------------

final class UnsupportedFileTypeFailure extends AppFailure {
  const UnsupportedFileTypeFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'UNSUPPORTED_FILE_TYPE';
}

/// The document is encrypted and needs a password for this operation.
final class PasswordRequiredFailure extends AppFailure {
  const PasswordRequiredFailure({super.cause, super.stackTrace});

  @override
  String get code => 'PASSWORD_REQUIRED';
}

final class WrongPasswordFailure extends AppFailure {
  const WrongPasswordFailure({super.cause, super.stackTrace});

  @override
  String get code => 'WRONG_PASSWORD';
}

/// The file is damaged or is not a valid document.
final class CorruptDocumentFailure extends AppFailure {
  const CorruptDocumentFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'CORRUPT_DOCUMENT';
}

/// The document uses a feature Velin cannot process yet (an unusual security
/// handler, an unknown stream filter, ...).
final class UnsupportedDocumentFeatureFailure extends AppFailure {
  const UnsupportedDocumentFeatureFailure({super.cause, super.stackTrace});

  @override
  String get code => 'UNSUPPORTED_DOCUMENT_FEATURE';
}

/// An operation that needs an encrypted document (e.g. unlocking) was given
/// one that is not encrypted.
final class DocumentNotEncryptedFailure extends AppFailure {
  const DocumentNotEncryptedFailure({super.cause, super.stackTrace});

  @override
  String get code => 'DOCUMENT_NOT_ENCRYPTED';
}

/// An image could not be decoded.
final class InvalidImageFailure extends AppFailure {
  const InvalidImageFailure({this.path, super.cause, super.stackTrace});

  final String? path;

  @override
  String get code => 'INVALID_IMAGE';
}

final class InvalidPageSelectionFailure extends AppFailure {
  const InvalidPageSelectionFailure(
    this.error, {
    super.cause,
    super.stackTrace,
  });

  final PageSelectionError error;

  @override
  String get code => 'INVALID_PAGE_SELECTION';
}

// ---------------------------------------------------------------------------
// Network
// ---------------------------------------------------------------------------

/// No connection, DNS failure, TLS failure or timeout.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({this.isTimeout = false, super.cause, super.stackTrace});

  final bool isTimeout;

  @override
  String get code => 'NETWORK_ERROR';
}

/// The server answered with an error status or an unreadable response.
final class ServerFailure extends AppFailure {
  const ServerFailure({this.statusCode, super.cause, super.stackTrace});

  final int? statusCode;

  @override
  String get code => 'SERVER_ERROR';
}

// ---------------------------------------------------------------------------
// Feature specific
//
// These live here (rather than in their feature) so the hierarchy stays
// sealed and every switch remains exhaustive.
// ---------------------------------------------------------------------------

final class DictionaryEntryNotFoundFailure extends AppFailure {
  const DictionaryEntryNotFoundFailure(
    this.word, {
    super.cause,
    super.stackTrace,
  });

  final String word;

  @override
  String get code => 'DICTIONARY_ENTRY_NOT_FOUND';
}

// ---------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------

final class CancelledFailure extends AppFailure {
  const CancelledFailure({super.cause, super.stackTrace});

  @override
  bool get isCancellation => true;

  @override
  String get code => 'CANCELLED';
}

/// Anything we did not anticipate. This is a bug: it is logged as SEVERE and
/// the user sees a generic message.
final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({super.cause, super.stackTrace});

  @override
  bool get isUnexpected => true;

  @override
  String get code => 'UNEXPECTED';
}
