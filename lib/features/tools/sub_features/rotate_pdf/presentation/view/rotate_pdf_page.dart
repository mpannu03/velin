import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class RotatePdfPage extends StatelessWidget {
  const RotatePdfPage({this.initialFile, super.key});

  /// The PDF to start with, if any.
  final String? initialFile;

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      RotatePdfCubit,
      RotatePdfState,
      RotatePdfViewModel,
      RotatePdfActions
    >(
      initialFile: initialFile,
      create: getIt.call<RotatePdfCubit>,
      viewModel: RotatePdfViewModel.fromState,
      actions: (context, cubit) =>
          RotatePdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          RotatePdfView(viewModel: viewModel, actions: actions),
    );
  }
}
