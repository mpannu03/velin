import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/sub_features/sub_features.dart';
import 'package:velin/features/tools/widgets/widgets.dart';
import 'package:velin/shared/extensions/extensions.dart';

class PdfToImageDesktopLayout extends StatelessWidget {
  const PdfToImageDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final PdfToImageViewModel viewModel;
  final PdfToImageActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null &&
        viewModel.inputFilePath!.trim().isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsPdfToImage,
      description: l10n.toolsPdfToImageIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsPdfToImageFormatSectionTitle,
            child: FormatSelector(
              format: viewModel.format,
              onFormatChanged: actions.onFormatChanged,
            ),
          ),
          ToolSectionCard(
            title: l10n.toolsPdfToImageColorSectionTitle,
            child: ColorModeSelector(
              colorMode: viewModel.colorMode,
              onColorModeChanged: actions.onColorModeChanged,
            ),
          ),
          ToolSectionCard(
            title: l10n.toolsPdfToImageResolutionSectionTitle,
            child: ResolutionEditor(
              quality: viewModel.quality,
              onQualityChanged: actions.onQualityChanged,
              supportsQuality: viewModel.supportsQuality,
              dpi: viewModel.dpi,
              onDpiChanged: actions.onDpiChanged,
            ),
          ),
          ToolSectionCard(
            title: l10n.toolsPdfToImagePagesSectionTitle,
            child: PageScopeEditor<PdfToImagePageScope>(
              allPagesScope: PdfToImagePageScope.allPages,
              selectedPagesScope: PdfToImagePageScope.selectedPages,
              scope: viewModel.scope,
              requiresSelection: viewModel.scope.requiresSelection,
              allPagesLabel: l10n.toolsPdfToImageScopeAll,
              selectedPagesLabel: l10n.toolsPdfToImageScopeSelected,
              onScopeChanged: actions.onScopeChanged,
              selection: viewModel.selection,
              selectionFieldKey: const ValueKey('pdf-to-image-page-selection'),
              selectionHintText: l10n.toolsPdfToImageSelectionHint,
              selectionHelperText: l10n.toolsPdfToImageSelectionHelper,
              onSelectionChanged: actions.onSelectionChanged,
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
              submittingText: l10n.toolsPdfToImageSubmitting,
              canAction: viewModel.canConvert,
              icon: Icons.image_outlined,
              label: l10n.toolsPdfToImageButton,
              hintText: l10n.toolsPdfToImageButtonDisabledHint,
              onAction: actions.onConvert,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsPdfToImageSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
