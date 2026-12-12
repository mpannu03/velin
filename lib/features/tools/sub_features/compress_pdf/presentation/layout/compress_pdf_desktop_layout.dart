import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class CompressPdfDesktopLayout extends StatelessWidget {
  const CompressPdfDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final CompressPdfViewModel viewModel;
  final CompressPdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null &&
        viewModel.inputFilePath!.trim().isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsCompressPdf,
      description: l10n.toolsCompressIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsCompressQualitySectionTitle,
            child: QualityEditor(
              quality: viewModel.quality,
              onQualityChanged: actions.onQualityChanged,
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
              submittingText: l10n.toolsCompressSubmitting,
              canAction: viewModel.canCompress,
              icon: Icons.compress_outlined,
              label: l10n.toolsCompressButton,
              hintText: l10n.toolsCompressButtonDisabledHint,
              onAction: actions.onCompress,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsCompressSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          emptyStateDescription: l10n.toolsCompressSourceDescription,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
