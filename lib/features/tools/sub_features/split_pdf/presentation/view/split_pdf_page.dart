import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class SplitPdfPage extends StatelessWidget {
  const SplitPdfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      SplitPdfCubit,
      SplitPdfState,
      SplitPdfViewModel,
      SplitPdfActions
    >(
      create: getIt.call<SplitPdfCubit>,
      viewModel: SplitPdfViewModel.fromState,
      actions: (context, cubit) =>
          SplitPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          SplitPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
