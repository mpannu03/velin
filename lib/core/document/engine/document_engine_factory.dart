import 'package:velin/core/document/document.dart';
import 'package:velin/core/document/engine/engine.dart';

/// Creates the [DocumentEngine] that can open a document.
///
/// Implemented in `engine`; features depend on this contract so they never
/// import an engine directly.
abstract interface class DocumentEngineFactory {
  /// A new engine for [document], chosen by its file extension. Throws
  /// [UnsupportedError] when no engine can open it.
  DocumentEngine create(Document document);
}
