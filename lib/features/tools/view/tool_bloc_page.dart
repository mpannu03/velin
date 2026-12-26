import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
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
    super.key,
  });

  final C Function() create;
  final VM Function(S state) viewModel;
  final A Function(BuildContext context, C cubit) actions;
  final Widget Function(VM viewModel, A actions) view;

  @override
  Widget build(BuildContext context) {
    return PagePreviewScope(
      renderer: getIt<PagePreviewRenderer>(),
      child: BlocProvider<C>(
        create: (_) => create(),
        child: _ToolBlocBody<C, S, VM, A>(page: this),
      ),
    );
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
