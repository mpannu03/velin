import 'package:velin/core/error/app_failure.dart';
import 'package:velin/features/document_workspace/widgets/document_open_error.dart';

import '../../../helpers/golden.dart';

void main() {
  viewGoldenTest(
    'locked document',
    fileName: 'document_open_error_locked',
    builder: () => DocumentOpenError(
      failure: const PasswordRequiredFailure(),
      onRetry: () {},
    ),
  );

  viewGoldenTest(
    'document that could not be opened',
    fileName: 'document_open_error_corrupt',
    builder: () => DocumentOpenError(
      failure: const CorruptDocumentFailure(),
      onRetry: () {},
    ),
  );
}
