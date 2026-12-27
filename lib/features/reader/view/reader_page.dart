import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/reader/bloc/bloc.dart';
import 'package:velin/features/reader/view/reader_actions.dart';
import 'package:velin/features/reader/view/reader_view.dart';
import 'package:velin/features/reader/view/reader_view_model.dart';
import 'package:velin/shared/extensions/extensions.dart';

/// The open documents. Needs a [ReaderBloc] above it: the window's title bar
/// shows the same documents as tabs.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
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
