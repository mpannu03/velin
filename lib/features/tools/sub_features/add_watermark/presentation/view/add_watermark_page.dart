import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class AddWatermarkPage extends StatelessWidget {
  const AddWatermarkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      AddWatermarkCubit,
      AddWatermarkState,
      AddWatermarkViewModel,
      AddWatermarkActions
    >(
      create: getIt.call<AddWatermarkCubit>,
      viewModel: AddWatermarkViewModel.fromState,
      actions: (context, cubit) =>
          AddWatermarkActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          AddWatermarkView(viewModel: viewModel, actions: actions),
    );
  }
}
