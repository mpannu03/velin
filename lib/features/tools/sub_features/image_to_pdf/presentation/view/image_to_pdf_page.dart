import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/tools/tools.dart';

class ImageToPdfPage extends StatelessWidget {
  const ImageToPdfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolBlocPage<
      ImageToPdfCubit,
      ImageToPdfState,
      ImageToPdfViewModel,
      ImageToPdfActions
    >(
      create: getIt.call<ImageToPdfCubit>,
      viewModel: ImageToPdfViewModel.fromState,
      actions: (context, cubit) =>
          ImageToPdfActions.of(cubit, onBack: context.pop),
      view: (viewModel, actions) =>
          ImageToPdfView(viewModel: viewModel, actions: actions),
    );
  }
}
