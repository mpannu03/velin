import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class SplitPdfPage extends StatelessWidget {
  const SplitPdfPage({this.initialFile, super.key});

  /// The PDF to start with, if any.
  final String? initialFile;

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      SplitPdfCubit,
      SplitPdfState,
      SplitPdfViewModel,
      SplitPdfActions
    >(
      initialFile: initialFile,
      create: getIt.call<SplitPdfCubit>,
      viewModel: SplitPdfViewModel.fromState,
      actions: (context, cubit) =>
          SplitPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          SplitPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
