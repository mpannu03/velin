import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class PdfToImagePage extends StatelessWidget {
  const PdfToImagePage({this.initialFile, super.key});

  /// The PDF to start with, if any.
  final String? initialFile;

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      PdfToImageCubit,
      PdfToImageState,
      PdfToImageViewModel,
      PdfToImageActions
    >(
      initialFile: initialFile,
      create: getIt.call<PdfToImageCubit>,
      viewModel: PdfToImageViewModel.fromState,
      actions: (context, cubit) =>
          PdfToImageActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          PdfToImageView(viewModel: viewModel, actions: actions),
    );
  }
}
