import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/features/reader/widgets/reader_document_tab.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

/// The open documents as tabs on the window frame, with a button to open
/// another. Tabs shrink to fit, down to a readable width, then scroll.
class ReaderDocumentTabs extends StatelessWidget {
  const ReaderDocumentTabs({
    required this.documents,
    required this.selectedDocument,
    required this.onDocumentSelected,
    required this.onDocumentClosed,
    required this.onOpenDocument,
    super.key,
  });

  final List<Document> documents;

  /// The document on screen; `null` while another section is shown.
  final Document? selectedDocument;
  final ValueChanged<Document> onDocumentSelected;
  final ValueChanged<Document> onDocumentClosed;
  final VoidCallback onOpenDocument;

  static const height = 38.0;
  static const _maxTabWidth = 226.0;
  static const _minTabWidth = 96.0;
  static const _buttonSize = 32.0;
  static const double _gap = AppSpacing.xxs;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final room = constraints.maxWidth - _buttonSize - AppSpacing.xs;
          final tabWidth = documents.isEmpty
              ? _maxTabWidth
              : (room / documents.length - _gap).clamp(
                  _minTabWidth,
                  _maxTabWidth,
                );

          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.max(0, room)),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final document in documents)
                        Padding(
                          key: ValueKey(document.path),
                          padding: const EdgeInsetsDirectional.only(end: _gap),
                          child: ReaderDocumentTab(
                            document: document,
                            maxWidth: tabWidth,
                            isSelected: document == selectedDocument,
                            onSelected: onDocumentSelected,
                            onClosed: onDocumentClosed,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Center(
                child: IconButton(
                  icon: const Icon(Icons.add, size: 18),
                  tooltip: context.l10n.commonOpenDocument,
                  onPressed: onOpenDocument,
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(_buttonSize),
                    minimumSize: const Size.square(_buttonSize),
                    foregroundColor: palette.onFrame,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
