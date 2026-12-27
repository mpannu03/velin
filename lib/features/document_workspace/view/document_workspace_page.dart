import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/document_workspace/bloc/bloc.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/features/document_workspace/view/document_workspace_actions.dart';
import 'package:velin/features/document_workspace/view/document_workspace_view.dart';
import 'package:velin/features/document_workspace/view/document_workspace_view_model.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/widgets/widgets.dart';

class DocumentWorkspacePage extends StatefulWidget {
  const DocumentWorkspacePage({required this.document, super.key});

  final Document document;

  @override
  State<DocumentWorkspacePage> createState() => _DocumentWorkspacePageState();
}

class _DocumentWorkspacePageState extends State<DocumentWorkspacePage> {
  /// Created once per page. The bloc, the viewer and the toolbar must share
  /// one engine: a new engine per rebuild left the toolbar driving a viewer
  /// controller that no viewer was attached to.
  late final DocumentEngine _engine = getIt<DocumentEngineFactory>().create(
    widget.document,
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<DocumentWorkspaceBloc>(param1: _engine)
                ..add(const DocumentWorkspaceStarted()),
        ),
        BlocProvider(create: (_) => getIt<DictionaryCubit>()),
      ],
      child: BlocBuilder<DocumentWorkspaceBloc, DocumentWorkspaceState>(
        builder: (context, state) {
          return switch (state) {
            DocumentWorkspaceInitial() => const Center(
              child: CircularProgressIndicator(),
            ),

            DocumentWorkspaceOpening(:final initialPageNumber) =>
              _DocumentWorkspaceHost(
                engine: _engine,
                filePath: widget.document.path,
                initialPageNumber: initialPageNumber,
              ),

            DocumentWorkspaceLoaded() => _DocumentWorkspaceHost(
              engine: _engine,
              filePath: widget.document.path,
              initialPageNumber: null,
            ),

            DocumentWorkspaceError(:final message) => Center(
              child: Text(message),
            ),
          };
        },
      ),
    );
  }
}

class _DocumentWorkspaceHost extends StatefulWidget {
  const _DocumentWorkspaceHost({
    required this.engine,
    required this.filePath,
    required this.initialPageNumber,
  });

  final DocumentEngine engine;
  final String filePath;
  final int? initialPageNumber;

  @override
  State<_DocumentWorkspaceHost> createState() => _DocumentWorkspaceHostState();
}

class _DocumentWorkspaceHostState extends State<_DocumentWorkspaceHost> {
  /// Keeps the viewer's state when it moves from the opening layout into the
  /// loaded one. Without it Flutter rebuilt the viewer, which loaded the
  /// document twice and detached the engine's controller.
  final GlobalKey _viewerKey = GlobalKey();

  Widget? _documentViewer;

  late final DocumentWorkspaceActions _actions = DocumentWorkspaceActions.of(
    context.read<DocumentWorkspaceBloc>(),
    context.read<DictionaryCubit>(),
    widget.engine.actions,
    navigate: context.go,
    filePath: widget.filePath,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _documentViewer ??= KeyedSubtree(
      key: _viewerKey,
      child: widget.engine.buildViewer(
        config: DocumentEngineConfig(
          backgroundColor: AppPalette.of(context).desk,
          passwordProvider: () => showPasswordDialog(context: context),
          initialPageNumber: widget.initialPageNumber,
          openingZoom: getIt<SettingsRepository>().current.openingZoom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final documentViewer = _documentViewer!;

    return BlocConsumer<DocumentWorkspaceBloc, DocumentWorkspaceState>(
      listenWhen: (previous, current) =>
          _lookupRequest(previous) != _lookupRequest(current),
      listener: (context, state) {
        if (_lookupRequest(state) case final request?) {
          unawaited(context.read<DictionaryCubit>().lookup(request.text));
        }
      },
      builder: (context, state) {
        return switch (state) {
          DocumentWorkspaceOpening() => Stack(
            fit: StackFit.expand,
            children: [
              documentViewer,
              const Center(child: CircularProgressIndicator()),
            ],
          ),

          DocumentWorkspaceLoaded() =>
            BlocBuilder<DictionaryCubit, DictionaryState>(
              builder: (context, dictionaryState) => DocumentWorkspaceView(
                viewModel: DocumentWorkspaceViewModel.fromState(
                  state,
                  capabilities: widget.engine.capabilities,
                  dictionaryState: dictionaryState,
                ),
                actions: _actions,
                documentViewer: documentViewer,
              ),
            ),

          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  static DictionaryLookupRequest? _lookupRequest(
    DocumentWorkspaceState state,
  ) => state is DocumentWorkspaceLoaded ? state.dictionaryLookupRequest : null;
}
