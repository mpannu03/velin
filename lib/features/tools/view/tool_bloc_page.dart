import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/features/tools/bloc/tool_file_input.dart';
import 'package:velin/features/tools/widgets/file_selection/page_preview_scope.dart';

/// Connects a tool screen to its cubit.
///
/// Provides the cubit from [create], builds the screen's actions once with
/// [actions], and rebuilds [view] only when the ViewModel that [viewModel]
/// derives from the state changes (ViewModels compare by value). Also gives
/// the file pickers in it their page previews ([PagePreviewScope]).
class ToolBlocPage<C extends BlocBase<S>, S, VM, A> extends StatelessWidget {
  const ToolBlocPage({
    required this.create,
    required this.viewModel,
    required this.actions,
    required this.view,
    this.initialFile,
    super.key,
  });

  /// The PDF the tool starts with, if its cubit is a [ToolFileInput].
  final String? initialFile;

  final C Function() create;
  final VM Function(S state) viewModel;
  final A Function(BuildContext context, C cubit) actions;
  final Widget Function(VM viewModel, A actions) view;

  @override
  Widget build(BuildContext context) {
    return PagePreviewScope(
      renderer: getIt<PagePreviewRenderer>(),
      child: BlocProvider<C>(
        create: (_) => _createCubit(),
        child: _ToolBlocBody<C, S, VM, A>(page: this),
      ),
    );
  }

  C _createCubit() {
    final cubit = create();
    if ((cubit, initialFile) case (final ToolFileInput input, final file?)) {
      input.openFile(file);
    }
    return cubit;
  }
}

class _ToolBlocBody<C extends BlocBase<S>, S, VM, A> extends StatefulWidget {
  const _ToolBlocBody({required this.page});

  final ToolBlocPage<C, S, VM, A> page;

  @override
  State<_ToolBlocBody<C, S, VM, A>> createState() =>
      _ToolBlocBodyState<C, S, VM, A>();
}

class _ToolBlocBodyState<C extends BlocBase<S>, S, VM, A>
    extends State<_ToolBlocBody<C, S, VM, A>> {
  late final A _actions = widget.page.actions(context, context.read<C>());

  @override
  Widget build(BuildContext context) {
    return BlocSelector<C, S, VM>(
      selector: widget.page.viewModel,
      builder: (_, viewModel) => widget.page.view(viewModel, _actions),
    );
  }
}
