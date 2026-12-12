import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class DecryptPdfPage extends StatelessWidget {
  const DecryptPdfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      DecryptPdfCubit,
      DecryptPdfState,
      DecryptPdfViewModel,
      DecryptPdfActions
    >(
      create: getIt.call<DecryptPdfCubit>,
      viewModel: DecryptPdfViewModel.fromState,
      actions: (context, cubit) =>
          DecryptPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          DecryptPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
