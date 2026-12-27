import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class ExtractPdfPage extends StatelessWidget {
  const ExtractPdfPage({this.initialFile, super.key});

  /// The PDF to start with, if any.
  final String? initialFile;

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      ExtractPdfCubit,
      ExtractPdfState,
      ExtractPdfViewModel,
      ExtractPdfActions
    >(
      initialFile: initialFile,
      create: getIt.call<ExtractPdfCubit>,
      viewModel: ExtractPdfViewModel.fromState,
      actions: (context, cubit) =>
          ExtractPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          ExtractPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
