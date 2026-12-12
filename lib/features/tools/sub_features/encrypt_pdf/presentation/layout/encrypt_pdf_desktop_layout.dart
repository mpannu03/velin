import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class EncryptPdfDesktopLayout extends StatelessWidget {
  const EncryptPdfDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final EncryptPdfViewModel viewModel;
  final EncryptPdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null &&
        viewModel.inputFilePath!.trim().isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsProtectPdf,
      description: l10n.toolsProtectIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsProtectPasswordSectionTitle,
            child: PasswordEditor(
              userPassword: viewModel.userPassword,
              ownerPassword: viewModel.ownerPassword,
              onUserPasswordChanged: actions.onUserPasswordChanged,
              onOwnerPasswordChanged: actions.onOwnerPasswordChanged,
            ),
          ),
          ToolSectionCard(
            title: l10n.toolsProtectSecuritySectionTitle,
            child: SecurityEditor(
              level: viewModel.level,
              permissions: viewModel.permissions,
              onLevelChanged: actions.onLevelChanged,
              onPermissionsChanged: actions.onPermissionsChanged,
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
              submittingText: l10n.toolsProtectSubmitting,
              canAction: viewModel.canProtect,
              icon: Icons.lock_outline,
              label: l10n.toolsProtectButton,
              hintText: l10n.toolsProtectButtonDisabledHint,
              onAction: actions.onProtect,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsProtectSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          emptyStateDescription: l10n.toolsProtectAlreadyProtectedDescription,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
