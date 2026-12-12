import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class ExtractPdfPage extends StatelessWidget {
  const ExtractPdfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      ExtractPdfCubit,
      ExtractPdfState,
      ExtractPdfViewModel,
      ExtractPdfActions
    >(
      create: getIt.call<ExtractPdfCubit>,
      viewModel: ExtractPdfViewModel.fromState,
      actions: (context, cubit) =>
          ExtractPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          ExtractPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
