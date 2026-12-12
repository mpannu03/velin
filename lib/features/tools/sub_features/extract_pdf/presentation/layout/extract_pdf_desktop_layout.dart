import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class ExtractPdfDesktopLayout extends StatelessWidget {
  const ExtractPdfDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final ExtractPdfViewModel viewModel;
  final ExtractPdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null && viewModel.inputFilePath!.isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsExtractPdf,
      description: l10n.toolsExtractIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsExtractSelectionSectionTitle,
            child: PageSelectionField(
              value: viewModel.pageSelection ?? '',
              fieldKey: const ValueKey('extract-page-selection'),
              width: 260,
              hintText: l10n.toolsExtractSelectionHint,
              onSubmitted: actions.onSelectionChanged,
            ),
          ),
          OutputFilePicker(
            fileName: viewModel.outputFileName,
            directoryPath: viewModel.outputDirectory,
            onFileNameChanged: actions.onOutputFileNameChanged,
            onChooseFolder: actions.onChooseOutputFolder,
          ),
        ],
      ],
      action: hasInputFile
          ? ToolActionBar(
              isSubmitting: viewModel.isSubmitting,
              task: actions.task,
              submittingText: l10n.toolsExtractSubmitting,
              canAction: viewModel.canExtract,
              icon: Icons.content_cut_outlined,
              label: l10n.toolsExtractButton,
              hintText: l10n.toolsExtractButtonDisabledHint,
              onAction: actions.onExtract,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsExtractSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
