import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class AddWatermarkPage extends StatelessWidget {
  const AddWatermarkPage({this.initialFile, super.key});

  /// The PDF to start with, if any.
  final String? initialFile;

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      AddWatermarkCubit,
      AddWatermarkState,
      AddWatermarkViewModel,
      AddWatermarkActions
    >(
      initialFile: initialFile,
      create: getIt.call<AddWatermarkCubit>,
      viewModel: AddWatermarkViewModel.fromState,
      actions: (context, cubit) =>
          AddWatermarkActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          AddWatermarkView(viewModel: viewModel, actions: actions),
    );
  }
}
