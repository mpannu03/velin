import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class MergePdfDesktopLayout extends StatelessWidget {
  const MergePdfDesktopLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final MergePdfViewModel viewModel;
  final MergePdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFiles = viewModel.inputs.isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsMergePdf,
      description: l10n.toolsMergeIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFiles) ...[
          OutputFilePicker(
            fileName: viewModel.outputFileName,
            directoryPath: viewModel.outputDirectory,
            onFileNameChanged: actions.onOutputFileNameChanged,
            onChooseFolder: actions.onChooseOutputFolder,
          ),
        ],
      ],
      action: hasInputFiles
          ? ToolActionBar(
              isSubmitting: viewModel.isSubmitting,
              task: actions.task,
              submittingText: l10n.toolsMergeSubmitting,
              canAction: viewModel.canMerge,
              icon: Icons.merge_type,
              label: l10n.toolsMergeButton,
              hintText: l10n.toolsMergeButtonDisabledHint,
              onAction: actions.onMerge,
            )
          : null,
      child: MultiFilePicker(
        filePaths: [for (final input in viewModel.inputs) input.filePath],
        pageSelections: [
          for (final input in viewModel.inputs) input.pageSelection,
        ],
        showPageSelection: true,
        emptyStateDescription: l10n.toolsMergeNoFilesDescription,
        onAddFiles: actions.onAddFiles,
        onRemoveFile: actions.onRemoveFile,
        onReorderItem: actions.onReorder,
        onPageSelectionChanged: actions.onPageSelectionChanged,
      ),
    );
  }
}
