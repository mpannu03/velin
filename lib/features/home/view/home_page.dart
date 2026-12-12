import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/bloc/bloc.dart';
import 'package:velin/features/home/view/home_actions.dart';
import 'package:velin/features/home/view/home_view.dart';
import 'package:velin/features/home/view/home_view_model.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<HomeBloc>()..add(const HomeStarted()),
      child: BlocListener<HomeBloc, HomeState>(
        listenWhen: (previous, current) =>
            previous.openToken != current.openToken,
        listener: (context, state) => context.go('/reader'),
        child: const _HomeBody(),
      ),
    );
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody();

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  late final HomeActions _actions = HomeActions.of(
    context.read<HomeBloc>(),
    navigate: context.go,
    thumbnails: getIt<ThumbnailRepository>(),
  );

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeBloc, HomeState, HomeViewModel>(
      selector: HomeViewModel.fromState,
      builder: (_, viewModel) {
        return HomeView(viewModel: viewModel, actions: _actions);
      },
    );
  }
}
