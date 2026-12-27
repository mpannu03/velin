/// A tool that can start with a file already chosen, e.g. the document that
/// is open in the reader.
abstract interface class ToolFileInput {
  /// Takes the PDF at [filePath] as if the user had picked it.
  void openFile(String filePath);
}
