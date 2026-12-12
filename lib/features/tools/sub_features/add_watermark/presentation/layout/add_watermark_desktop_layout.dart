import 'package:material_ui/material_ui.dart';

import 'package:velin/features/tools/tools.dart';
import 'package:velin/shared/extensions/extensions.dart';

class AddWatermarkDesktopLayout extends StatelessWidget {
  const AddWatermarkDesktopLayout({
    super.key,
    required this.viewModel,
    required this.actions,
  });

  final AddWatermarkViewModel viewModel;
  final AddWatermarkActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasInputFile =
        viewModel.inputFilePath != null &&
        viewModel.inputFilePath!.trim().isNotEmpty;

    return ToolScaffold(
      title: l10n.toolsWatermark,
      description: l10n.toolsWatermarkIntro,
      onBack: actions.onBack,
      settings: [
        if (hasInputFile) ...[
          ToolSectionCard(
            title: l10n.toolsWatermarkTypeSectionTitle,
            child: WatermarkContentEditor(
              type: viewModel.type,
              text: viewModel.text,
              imageFilePath: viewModel.imageFilePath,
              fontName: viewModel.fontName,
              fontSize: viewModel.fontSize,
              colorHex: viewModel.colorHex,
              imageWidthPercent: viewModel.imageWidthPercent,
              onTypeChanged: actions.onTypeChanged,
              onTextChanged: actions.onTextChanged,
              onFontNameChanged: actions.onFontNameChanged,
              onFontSizeChanged: actions.onFontSizeChanged,
              onColorHexChanged: actions.onColorHexChanged,
              onPickWatermarkImage: actions.onPickWatermarkImage,
              onClearWatermarkImage: actions.onClearWatermarkImage,
              onImageWidthPercentChanged: actions.onImageWidthPercentChanged,
            ),
          ),
          ToolSectionCard(
            title: l10n.toolsWatermarkStyleSectionTitle,
            child: StyleEditor(
              opacity: viewModel.opacity,
              rotation: viewModel.rotation,
              position: viewModel.position,
              xOffset: viewModel.xOffset,
              yOffset: viewModel.yOffset,
              layer: viewModel.layer,
              onOpacityChanged: actions.onOpacityChanged,
              onRotationChanged: actions.onRotationChanged,
              onPositionChanged: actions.onPositionChanged,
              onXOffsetChanged: actions.onXOffsetChanged,
              onYOffsetChanged: actions.onYOffsetChanged,
              onLayerChanged: actions.onLayerChanged,
            ),
          ),
          ToolSectionCard(
            title: l10n.toolsWatermarkPagesSectionTitle,
            child: PageScopeEditor<WatermarkPageScope>(
              allPagesScope: WatermarkPageScope.allPages,
              selectedPagesScope: WatermarkPageScope.selectedPages,
              scope: viewModel.scope,
              requiresSelection: viewModel.scope.requiresSelection,
              scopeKey: const ValueKey('add-watermark-scope'),
              allPagesLabel: l10n.toolsWatermarkScopeAll,
              selectedPagesLabel: l10n.toolsWatermarkScopeSelected,
              onScopeChanged: actions.onScopeChanged,
              selection: viewModel.selection,
              selectionFieldKey: const ValueKey('add-watermark-page-selection'),
              selectionHintText: l10n.toolsWatermarkSelectionHint,
              selectionHelperText: l10n.toolsWatermarkSelectionHelper,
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
              submittingText: l10n.toolsWatermarkSubmitting,
              canAction: viewModel.canApplyWatermark,
              icon: Icons.water_outlined,
              label: l10n.toolsWatermarkButton,
              hintText: l10n.toolsWatermarkButtonDisabledHint,
              onAction: actions.onApplyWatermark,
            )
          : null,
      child: ToolSectionCard(
        title: l10n.toolsWatermarkSourceSectionTitle,
        child: SingleFilePicker(
          filePath: viewModel.inputFilePath,
          emptyStateDescription: l10n.toolsWatermarkSourceDescription,
          onPickFile: actions.onPickFile,
        ),
      ),
    );
  }
}
