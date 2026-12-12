import 'package:material_ui/material_ui.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';
import 'package:velin/shared/theme/theme.dart';

class ImageToPdfDesktopLayout extends StatelessWidget {
  const ImageToPdfDesktopLayout({
    required this.viewModel,
    required this.actions,
    super.key,
  });

  final ImageToPdfViewModel viewModel;
  final ImageToPdfActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasImages = viewModel.inputs.isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsImageToPdf,
      description: l10n.toolsImageToPdfIntro,
      onBack: actions.onBack,
      settings: [
        if (hasImages) ...[
          ToolSectionCard(
            title: l10n.toolsImageToPdfPageSetupSectionTitle,
            child: _PageSetupEditor(viewModel: viewModel, actions: actions),
          ),
          OutputFilePicker(
            fileName: viewModel.outputFileName,
            directoryPath: viewModel.outputDirectory,
            onFileNameChanged: actions.onOutputFileNameChanged,
            onChooseFolder: actions.onChooseOutputFolder,
          ),
        ],
      ],
      action: hasImages
          ? ToolActionBar(
              isSubmitting: viewModel.isSubmitting,
              task: actions.task,
              submittingText: l10n.toolsImageToPdfSubmitting,
              canAction: viewModel.canConvert,
              icon: Icons.picture_as_pdf_outlined,
              label: l10n.toolsImageToPdfButton,
              hintText: l10n.toolsImageToPdfButtonDisabledHint,
              onAction: actions.onConvert,
            )
          : null,
      child: ImageFilePicker(
        filePaths: [for (final input in viewModel.inputs) input.filePath],
        viewMode: viewModel.viewMode,
        emptyStateDescription: l10n.toolsImageToPdfNoImagesDescription,
        onAddFiles: actions.onAddImages,
        onRemoveFile: actions.onRemoveImage,
        onReorderItem: actions.onReorder,
        onViewModeChanged: actions.onViewModeChanged,
      ),
    );
  }
}

class _PageSetupEditor extends StatelessWidget {
  const _PageSetupEditor({required this.viewModel, required this.actions});

  final ImageToPdfViewModel viewModel;
  final ImageToPdfActions actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageSizeSelector(
          pageSize: viewModel.pageSize,
          onPageSizeChanged: actions.onPageSizeChanged,
        ),
        const SizedBox(height: AppSpacing.lg),
        OrientationSelector(
          orientation: viewModel.orientation,
          onOrientationChanged: actions.onOrientationChanged,
        ),
        const SizedBox(height: AppSpacing.lg),
        FitSelector(fit: viewModel.fit, onFitChanged: actions.onFitChanged),
      ],
    );
  }
}
