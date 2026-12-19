import 'package:velin/features/reader/reader.dart';

import '../../../helpers/golden.dart';

void main() {
  viewGoldenTest(
    'reader without documents',
    fileName: 'reader_empty',
    builder: () => ReaderView(
      viewModel: const ReaderViewModel(documents: []),
      actions: ReaderActions(
        onOpenDocument: () {},
        onDocumentSelected: (_) {},
        onDocumentClosed: (_) {},
      ),
    ),
  );
}
