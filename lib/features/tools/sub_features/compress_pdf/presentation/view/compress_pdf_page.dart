import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class CompressPdfPage extends StatelessWidget {
  const CompressPdfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      CompressPdfCubit,
      CompressPdfState,
      CompressPdfViewModel,
      CompressPdfActions
    >(
      create: getIt.call<CompressPdfCubit>,
      viewModel: CompressPdfViewModel.fromState,
      actions: (context, cubit) =>
          CompressPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          CompressPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
