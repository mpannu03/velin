import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/app/commands/commands.dart';
import 'package:velin/app/navigation/app_navigation.dart';
import 'package:velin/app/navigation/desktop_navigation.dart';
import 'package:velin/app/navigation/mobile_navigation.dart';
import 'package:velin/app/shell/desktop_shell.dart';
import 'package:velin/app/shell/mobile_shell.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/platform/platform.dart';
import 'package:velin/features/reader/reader.dart';

class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  AppNavigationItem get _selectedItem =>
      AppNavigationItem.values[navigationShell.currentIndex];

  @override
  Widget build(BuildContext context) {
    return switch (appPlatform) {
      AppPlatform.desktop => BlocListener<ReaderBloc, ReaderState>(
        listenWhen: (previous, current) =>
            _documentsOf(previous).isNotEmpty && _documentsOf(current).isEmpty,
        listener: (context, _) {
          // The reader is reached through its tabs only: without any, its
          // empty page would be a dead end.
          if (_selectedItem == AppNavigationItem.reader) {
            _onItemSelected(AppNavigationItem.home);
          }
        },
        child: DesktopShell(
          tabs: BlocBuilder<ReaderBloc, ReaderState>(builder: _buildTabs),
          navigation: DesktopNavigation(
            selectedItem: _selectedItem,
            onItemSelected: _onItemSelected,
          ),
          child: navigationShell,
        ),
      ),
      AppPlatform.mobile => MobileShell(
        child: Column(
          children: [
            Expanded(child: navigationShell),
            MobileNavigation(
              selectedItem: _selectedItem,
              onItemSelected: _onItemSelected,
            ),
          ],
        ),
      ),
    };
  }

  Widget _buildTabs(BuildContext context, ReaderState state) {
    final actions = ReaderActions.of(context.read<ReaderBloc>());
    final isReading = _selectedItem == AppNavigationItem.reader;

    return ReaderDocumentTabs(
      documents: _documentsOf(state),
      selectedDocument: isReading && state is ReaderLoaded
          ? state.selectedDocument
          : null,
      onDocumentSelected: (document) {
        actions.onDocumentSelected(document);
        if (!isReading) _onItemSelected(AppNavigationItem.reader);
      },
      onDocumentClosed: actions.onDocumentClosed,
      onOpenDocument: () => Actions.maybeInvoke(
        context,
        const AppCommandIntent(AppCommand.openDocument),
      ),
    );
  }

  static List<Document> _documentsOf(ReaderState state) =>
      state is ReaderLoaded ? state.documents : const [];

  void _onItemSelected(AppNavigationItem item) {
    navigationShell.goBranch(
      item.index,
      initialLocation: item.index == navigationShell.currentIndex,
    );
  }
}
