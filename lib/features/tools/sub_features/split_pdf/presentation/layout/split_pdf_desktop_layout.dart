import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class SplitPdfDesktopLayout extends StatelessWidget {
  const SplitPdfDesktopLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final SplitPdfViewModel viewModel;
  final SplitPdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null && viewModel.inputFilePath!.isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsSplitPdf,
      description: l10n.toolsSplitIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsSplitModeSectionTitle,
            child: SplitModeEditor(
              mode: viewModel.mode,
              onModeChanged: actions.onModeChanged,
              pageCount: viewModel.pageCount,
              onPageCountChanged: actions.onPageCountChanged,
              selections: viewModel.selections,
              onSelectionChanged: actions.onSelectionChanged,
              onAddSelection: actions.onAddSelection,
              onRemoveSelection: actions.onRemoveSelection,
            ),
          ),
          OutputFilePicker(
            fileName: '',
            directoryPath: viewModel.outputDirectory,
            showFileName: false,
            onFileNameChanged: (_) {},
            onChooseFolder: actions.onChooseOutputFolder,
          ),
        ],
      ],
      action: hasInputFile
          ? ToolActionBar(
              isSubmitting: viewModel.isSubmitting,
              task: actions.task,
              submittingText: l10n.toolsSplitSubmitting,
              canAction: viewModel.canSplit,
              icon: Icons.call_split,
              label: l10n.toolsSplitButton,
              hintText: l10n.toolsSplitButtonDisabledHint,
              onAction: actions.onSplit,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsSplitSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
