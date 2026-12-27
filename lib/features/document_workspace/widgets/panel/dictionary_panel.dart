import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/features/document_workspace/models/models.dart';
import 'package:velin/features/document_workspace/widgets/panel/dictionary_entry_details.dart';
import 'package:velin/features/document_workspace/widgets/panel/empty_state_shell.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';
import 'package:velin/shared/widgets/widgets.dart';

class DictionaryPanel extends StatefulWidget {
  const DictionaryPanel({
    super.key,
    required this.dictionaryState,
    required this.onLookup,
    required this.onClear,
  });

  final DictionaryState dictionaryState;
  final ValueChanged<String> onLookup;
  final VoidCallback onClear;

  @override
  State<DictionaryPanel> createState() => _DictionaryPanelState();
}

class _DictionaryPanelState extends State<DictionaryPanel> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.dictionaryState.query ?? '',
    );
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant DictionaryPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.dictionaryState.query ?? '';
    if (next != oldWidget.dictionaryState.query &&
        next != _controller.text &&
        !_focusNode.hasFocus) {
      _controller.text = next;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      _handleClear();
      return;
    }
    widget.onLookup(query);
  }

  void _handleClear() {
    _controller.clear();
    widget.onClear();
    _focusNode.requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.dictionaryState;
    final hasText = _controller.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _handleSubmit(),
          decoration: InputDecoration(
            hintText: context.l10n.panelDictionaryHint,
            suffixIcon: hasText
                ? IconButton(
                    onPressed: _handleSubmit,
                    icon: const Icon(Symbols.search),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            isDense: true,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            if (state.query != null && state.query!.isNotEmpty)
              Expanded(
                child: Text(
                  state.query!,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            else
              const Spacer(),
            VelinToolButton(
              icon: Symbols.clear_all,
              toolTip: context.l10n.panelDictionaryClear,
              onPressed: _handleClear,
            ),
          ],
        ),
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: LinearProgressIndicator(minHeight: AppSpacing.xxs),
          ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(child: _buildBody(context, state)),
      ],
    );
  }

  Widget _buildBody(BuildContext context, DictionaryState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final query = state.query;
    if (query == null || query.trim().isEmpty) {
      return EmptyStateShell(
        icon: Symbols.dictionary,
        message: context.l10n.panelDictionaryEmpty,
      );
    }
    final entry = state.result;
    if (entry == null) {
      return EmptyStateShell(
        icon: Symbols.search_off,
        message: context.l10n.panelDictionaryNotFound,
      );
    }
    return DictionaryEntryDetails(entry: entry, onLookup: widget.onLookup);
  }
}
