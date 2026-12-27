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
      trailing: hasInputFiles
          ? OutlinedButton.icon(
              onPressed: actions.onAddFiles,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.toolsAddFiles),
            )
          : null,
      settings: [
        if (hasInputFiles) ...[
          MergeSummary(
            inputs: viewModel.inputs,
            totalPages: viewModel.totalPages,
          ),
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
              label: switch (viewModel.totalPages) {
                null || 0 => l10n.toolsMergeButton,
                final total => l10n.toolsMergeButtonPages(total),
              },
              hintText: l10n.toolsMergeButtonDisabledHint,
              onAction: actions.onMerge,
            )
          : null,
      child: hasInputFiles
          ? MergeFileList(inputs: viewModel.inputs, actions: actions)
          : FilePickerEmptyState(
              title: l10n.toolsNoFilesTitle,
              description: l10n.toolsMergeNoFilesDescription,
              buttonLabel: l10n.toolsAddFiles,
              onPressed: actions.onAddFiles,
            ),
    );
  }
}
