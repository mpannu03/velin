import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/features/reader/bloc/bloc.dart';
import 'package:velin/features/reader/view/reader_actions.dart';
import 'package:velin/features/reader/view/reader_view.dart';
import 'package:velin/features/reader/view/reader_view_model.dart';
import 'package:velin/shared/extensions/extensions.dart';

class ReaderPage extends StatelessWidget {
  const ReaderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReaderBloc>()..add(const ReaderStarted()),
      child: const _ReaderBody(),
    );
  }
}

class _ReaderBody extends StatefulWidget {
  const _ReaderBody();

  @override
  State<_ReaderBody> createState() => _ReaderBodyState();
}

class _ReaderBodyState extends State<_ReaderBody> {
  late final ReaderActions _actions = ReaderActions.of(
    context.read<ReaderBloc>(),
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderBloc, ReaderState>(
      builder: (context, state) {
        return switch (state) {
          ReaderInitial() ||
          ReaderLoading() => const Center(child: CircularProgressIndicator()),
          ReaderLoaded() => ReaderView(
            viewModel: ReaderViewModel.fromState(state),
            actions: _actions,
          ),
          ReaderError(:final failure) => Center(
            child: Text(failure.message(context.l10n)),
          ),
        };
      },
    );
  }
}
