import 'package:material_ui/material_ui.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/view/home_actions.dart';
import 'package:velin/features/home/view/home_view_model.dart';
import 'package:velin/features/home/widgets/widgets.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/widgets/widgets.dart';

/// Home on desktop: the document read last, large, next to the three before
/// it (below it on narrow windows); then a row of common tools and a
/// sortable, searchable table of all documents.
class HomeDesktopLayout extends StatefulWidget {
  const HomeDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final HomeViewModel viewModel;
  final HomeActions actions;

  /// Narrower than this, the other recent documents move below the current
  /// one.
  static const _sideBySideBreakpoint = 1000.0;

  @override
  State<HomeDesktopLayout> createState() => _HomeDesktopLayoutState();
}

class _HomeDesktopLayoutState extends State<HomeDesktopLayout> {
  RecentSortMode _sort = RecentSortMode.lastOpened;
  String _query = '';

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.xxl + AppSpacing.md,
    vertical: AppSpacing.xxl + AppSpacing.sm,
  );
  static const double _sectionGap = AppSpacing.xxl + AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: _padding,
        child: widget.viewModel.recentDocuments.isEmpty
            ? _buildEmpty(constraints.maxHeight - _padding.vertical)
            : _buildDocuments(context),
      ),
    );
  }

  Widget _buildTools() => HomeQuickTools(
    onToolSelected: widget.actions.onToolSelected,
    onBrowseTools: widget.actions.onBrowseTools,
  );

  /// The invitation in the middle of the page and the tools at its foot.
  Widget _buildEmpty(double height) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox.shrink(),
          RecentEmptyState(
            isOpening: widget.viewModel.isOpening,
            onOpenDocument: widget.actions.onOpenDocument,
          ),
          Padding(
            padding: const EdgeInsets.only(top: _sectionGap),
            child: _buildTools(),
          ),
        ],
      ),
    );
  }

  Widget _buildDocuments(BuildContext context) {
    final l10n = context.l10n;
    final latest = sortRecents(
      widget.viewModel.recentDocuments,
      RecentSortMode.lastOpened,
    );
    final searching = _query.trim().isNotEmpty;
    final rows = filterRecents(sortRecents(latest, _sort), _query);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hidden rather than removed while searching, so the search box
        // below keeps its place in the tree (and its focus and text).
        Visibility(
          visible: !searching,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LatestDocuments(
                documents: latest,
                isOpening: widget.viewModel.isOpening,
                actions: widget.actions,
              ),
              const SizedBox(height: _sectionGap),
              _buildTools(),
              const SizedBox(height: _sectionGap),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: HomeSectionTitle(
                searching ? l10n.homeRecent : l10n.homeAllDocuments,
                count: rows.length,
              ),
            ),
            SearchField(
              hintText: l10n.homeSearchHint,
              onChanged: (q) => setState(() => _query = q),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (rows.isEmpty)
          _NoResults(query: _query)
        else
          RecentTable(
            documents: rows,
            actions: widget.actions,
            sort: _sort,
            onSortChanged: (s) => setState(() => _sort = s),
          ),
      ],
    );
  }
}

/// The current document and the few before it.
class _LatestDocuments extends StatelessWidget {
  const _LatestDocuments({
    required this.documents,
    required this.isOpening,
    required this.actions,
  });

  /// Most recent first, never empty.
  final List<RecentDocument> documents;
  final bool isOpening;
  final HomeActions actions;

  @override
  Widget build(BuildContext context) {
    final current = CurrentDocument(
      document: documents.first,
      isOpening: isOpening,
      actions: actions,
    );
    final others = documents.skip(1).take(RecentShelf.maxItems).toList();
    if (others.isEmpty) return current;

    final shelf = RecentShelf(documents: others, actions: actions);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < HomeDesktopLayout._sideBySideBreakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              current,
              const SizedBox(height: AppSpacing.xxl),
              shelf,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: current),
            const SizedBox(width: AppSpacing.xxl + AppSpacing.lg),
            shelf,
          ],
        );
      },
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: Text(
        context.l10n.homeNoMatches(query),
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
