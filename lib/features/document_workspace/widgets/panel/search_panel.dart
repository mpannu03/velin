import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/features/document_workspace/widgets/panel/empty_state_shell.dart';
import 'package:velin/features/document_workspace/widgets/panel/panel_search_field.dart';
import 'package:velin/features/document_workspace/widgets/panel/search_result_item.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/widgets/widgets.dart';

class SearchPanel extends StatefulWidget {
  const SearchPanel({
    super.key,
    required this.searchState,
    required this.onTextSearch,
    required this.onClearSearch,
    required this.onTextSearchResultSelected,
  });

  final SearchState searchState;
  final void Function(String text, bool caseInsensitive) onTextSearch;
  final VoidCallback onClearSearch;
  final ValueChanged<TextSearchResult> onTextSearchResultSelected;

  @override
  State<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<SearchPanel> {
  // Closing the panel keeps the search; opening it again shows it.
  late final TextEditingController _controller = TextEditingController(
    text: widget.searchState.query,
  );
  final FocusNode _focusNode = FocusNode();

  bool _caseInsensitive = true;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _toggleCaseInsensitive() {
    setState(() => _caseInsensitive = !_caseInsensitive);
  }

  void _handleSubmit() {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      _handleClear();
      return;
    }
    widget.onTextSearch(query, _caseInsensitive);
  }

  void _handleClear() {
    _controller.clear();
    widget.onClearSearch();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final state = widget.searchState;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelSearchField(
          controller: _controller,
          focusNode: _focusNode,
          hintText: l10n.panelSearchInDocument,
          clearTooltip: l10n.panelSearchClear,
          onSubmitted: _handleSubmit,
          onCleared: _handleClear,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: state.results.isEmpty
                  ? const SizedBox.shrink()
                  : Text(
                      l10n.panelSearchResultCount(state.results.length),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
            ToolbarIconButton(
              icon: Symbols.match_case,
              tooltip: l10n.panelSearchToggleCaseSensitivity,
              onPressed: _toggleCaseInsensitive,
              isSelected: !_caseInsensitive,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(child: _buildResults(context)),
      ],
    );
  }

  Widget _buildResults(BuildContext context) {
    final state = widget.searchState;
    final query = state.query ?? '';

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.results.isEmpty) {
      return EmptyStateShell(
        icon: query.isEmpty ? Symbols.search : Symbols.search_off,
        message: query.isEmpty
            ? context.l10n.panelSearchEnterText
            : context.l10n.panelSearchNoMatchFound,
      );
    }
    return ListView.separated(
      itemCount: state.results.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final result = state.results[index];
        return SearchResultItem(
          result: result,
          query: query,
          isSelected: result.index == state.currentIndex,
          onTap: () => widget.onTextSearchResultSelected(result),
        );
      },
    );
  }
}
