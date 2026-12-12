import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class MergePdfPage extends StatelessWidget {
  const MergePdfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      MergePdfCubit,
      MergePdfState,
      MergePdfViewModel,
      MergePdfActions
    >(
      create: getIt.call<MergePdfCubit>,
      viewModel: MergePdfViewModel.fromState,
      actions: (context, cubit) =>
          MergePdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          MergePdfView(viewModel: viewModel, actions: actions),
    );
  }
}
