import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class DecryptPdfDesktopLayout extends StatelessWidget {
  const DecryptPdfDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final DecryptPdfViewModel viewModel;
  final DecryptPdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null &&
        viewModel.inputFilePath!.trim().isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsUnlockPdf,
      description: l10n.toolsUnlockIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsUnlockPasswordSectionTitle,
            child: PasswordField(
              fieldKey: const ValueKey('decrypt-password'),
              value: viewModel.password,
              labelText: l10n.toolsUnlockPasswordLabel,
              helperText: l10n.toolsUnlockPasswordHelper,
              onChanged: actions.onPasswordChanged,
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
              submittingText: l10n.toolsUnlockSubmitting,
              canAction: viewModel.canDecrypt,
              icon: Icons.lock_open_outlined,
              label: l10n.toolsUnlockButton,
              hintText: l10n.toolsUnlockButtonDisabledHint,
              onAction: actions.onUnlock,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsUnlockSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          emptyStateDescription: l10n.toolsUnlockAlreadyProtectedDescription,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
