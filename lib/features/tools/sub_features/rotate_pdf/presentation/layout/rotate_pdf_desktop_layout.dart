import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class RotatePdfDesktopLayout extends StatelessWidget {
  const RotatePdfDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final RotatePdfViewModel viewModel;
  final RotatePdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null &&
        viewModel.inputFilePath!.trim().isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsRotatePdf,
      description: l10n.toolsRotateIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsRotateDirectionSectionTitle,
            child: DirectionSelector(
              direction: viewModel.direction,
              onDirectionChanged: actions.onDirectionChanged,
            ),
          ),
          ToolSectionCard(
            title: l10n.toolsRotatePagesSectionTitle,
            child: PageScopeEditor<RotatePdfPageScope>(
              allPagesScope: RotatePdfPageScope.allPages,
              selectedPagesScope: RotatePdfPageScope.selectedPages,
              scope: viewModel.scope,
              requiresSelection: viewModel.scope.requiresSelection,
              allPagesLabel: l10n.toolsRotateScopeAll,
              selectedPagesLabel: l10n.toolsRotateScopeSelected,
              onScopeChanged: actions.onScopeChanged,
              selection: viewModel.selection,
              selectionFieldKey: const ValueKey('rotate-page-selection'),
              selectionHintText: l10n.toolsRotateSelectionHint,
              selectionHelperText: l10n.toolsRotateSelectionHelper,
              onSelectionChanged: actions.onSelectionChanged,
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
              submittingText: l10n.toolsRotateSubmitting,
              canAction: viewModel.canRotate,
              icon: Icons.rotate_right,
              label: l10n.toolsRotateButton,
              hintText: l10n.toolsRotateButtonDisabledHint,
              onAction: actions.onRotate,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsRotateSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
