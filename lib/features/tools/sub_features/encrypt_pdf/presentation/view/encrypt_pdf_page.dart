import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class EncryptPdfPage extends StatelessWidget {
  const EncryptPdfPage({this.initialFile, super.key});

  /// The PDF to start with, if any.
  final String? initialFile;

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      EncryptPdfCubit,
      EncryptPdfState,
      EncryptPdfViewModel,
      EncryptPdfActions
    >(
      initialFile: initialFile,
      create: getIt.call<EncryptPdfCubit>,
      viewModel: EncryptPdfViewModel.fromState,
      actions: (context, cubit) =>
          EncryptPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          EncryptPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
