import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class CompressPdfPage extends StatelessWidget {
  const CompressPdfPage({this.initialFile, super.key});

  /// The PDF to start with, if any.
  final String? initialFile;

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      CompressPdfCubit,
      CompressPdfState,
      CompressPdfViewModel,
      CompressPdfActions
    >(
      initialFile: initialFile,
      create: getIt.call<CompressPdfCubit>,
      viewModel: CompressPdfViewModel.fromState,
      actions: (context, cubit) =>
          CompressPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          CompressPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
