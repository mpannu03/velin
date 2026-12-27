import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/features/document_workspace/view/document_workspace_actions.dart';
import 'package:velin/features/document_workspace/view/document_workspace_view_model.dart';
import 'package:velin/features/document_workspace/widgets/panel/page_indicator.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/utils/utils.dart';
import 'package:velin/shared/widgets/widgets.dart';

/// The reader's single toolbar:
///
/// `[‹ page of total ›] | [− zoom% +] | [fit width][fit page] ……… [panels]`
class DocumentWorkspaceToolbar extends StatelessWidget {
  const DocumentWorkspaceToolbar({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final DocumentWorkspaceViewModel viewModel;
  final DocumentWorkspaceActions actions;

  static const _minHeight = 48.0;

  /// Narrower than this (at normal text size), the panel buttons lose their
  /// labels.
  static const _labelBreakpoint = 960.0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: context.l10n.readerToolbar,
      child: Container(
        constraints: const BoxConstraints(minHeight: _minHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Navigation(viewModel: viewModel, actions: actions),
              _Panels(
                viewModel: viewModel,
                actions: actions,
                showLabels:
                    constraints.maxWidth >=
                    MediaQuery.textScalerOf(context).scale(_labelBreakpoint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation({required this.viewModel, required this.actions});

  final DocumentWorkspaceViewModel viewModel;
  final DocumentWorkspaceActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final page = viewModel.currentPage;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ToolbarIconButton(
          icon: Icons.keyboard_arrow_up,
          tooltip: l10n.toolPreviousPage,
          onPressed: page != null && page > 1 ? actions.previousPage : null,
        ),
        PageIndicator(
          currentPage: page,
          pageCount: viewModel.pageCount,
          onGotoPage: actions.onGotoPage,
        ),
        ToolbarIconButton(
          icon: Icons.keyboard_arrow_down,
          tooltip: l10n.toolNextPage,
          onPressed: page != null && page < viewModel.pageCount
              ? actions.nextPage
              : null,
        ),
        const _Separator(),
        ToolbarIconButton(
          icon: Icons.remove,
          tooltip: l10n.toolZoomOut,
          onPressed: actions.zoomOut,
        ),
        SizedBox(
          // Fixed, so the buttons do not move as the zoom changes, but
          // scaled with the text so the label fits on one line.
          width: MediaQuery.textScalerOf(context).scale(48),
          child: Text(
            getPercentagefromDouble(viewModel.currentZoom),
            maxLines: 1,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ),
        ToolbarIconButton(
          icon: Icons.add,
          tooltip: l10n.toolZoomIn,
          onPressed: actions.zoomIn,
        ),
        const _Separator(),
        ToolbarIconButton(
          icon: Symbols.fit_page_width,
          tooltip: l10n.toolFitWidth,
          onPressed: actions.fitWidth,
        ),
        ToolbarIconButton(
          icon: Symbols.fit_page,
          tooltip: l10n.toolFitPage,
          onPressed: actions.fitPage,
        ),
      ],
    );
  }
}

class _Panels extends StatelessWidget {
  const _Panels({
    required this.viewModel,
    required this.actions,
    required this.showLabels,
  });

  final DocumentWorkspaceViewModel viewModel;
  final DocumentWorkspaceActions actions;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final capabilities = viewModel.capabilities;

    Widget toggle(WorkspacePanel panel, IconData icon) {
      final isSelected = viewModel.selectedPanel == panel;
      // Selecting the open panel again closes it (see the bloc).
      void onPressed() => actions.onPanelSelected(panel);

      return showLabels
          ? _PanelButton(
              icon: icon,
              label: panel.label(context),
              isSelected: isSelected,
              onPressed: onPressed,
            )
          : ToolbarIconButton(
              icon: icon,
              tooltip: panel.label(context),
              isSelected: isSelected,
              onPressed: onPressed,
            );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xxs,
      children: [
        if (capabilities.search) toggle(WorkspacePanel.search, Symbols.search),
        if (capabilities.bookmarks)
          toggle(WorkspacePanel.bookmarks, Symbols.bookmark),
        if (capabilities.comments)
          toggle(WorkspacePanel.comments, Symbols.comment),
        toggle(WorkspacePanel.dictionary, Symbols.dictionary),
        toggle(WorkspacePanel.tools, Icons.dashboard_customize_outlined),
      ],
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      selected: isSelected,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: isSelected
              ? colors.onPrimaryContainer
              : colors.onSurface,
          backgroundColor: isSelected ? colors.primaryContainer : null,
        ),
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}
