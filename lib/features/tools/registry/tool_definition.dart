import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/extensions/extensions.dart';

class ToolDefinition {
  const ToolDefinition({
    required this.id,
    required this.category,
    required this.icon,
    required this.route,
  });

  final ToolId id;
  final ToolCategory category;
  final IconData icon;
  final String route;

  /// The query parameter of [routeFor] with the file to start with.
  static const fileParameter = 'file';

  /// Whether the tool works on an existing PDF.
  bool get takesPdf => id != ToolId.imageToPdf;

  /// The tool's route, starting with the PDF at [filePath] when there is one
  /// and the tool takes one.
  String routeFor(String? filePath) {
    if (filePath == null || !takesPdf) return route;
    return Uri(
      path: route,
      queryParameters: {fileParameter: filePath},
    ).toString();
  }
}

enum ToolId {
  mergePdf,
  splitPdf,
  extractPdf,
  compressPdf,
  pdfToImage,
  imageToPdf,
  rotatePdf,
  protectPdf,
  unlockPdf,
  watermark,
}

enum ToolCategory { arrange, change, security }

extension ToolDefinitionX on ToolDefinition {
  String title(BuildContext context) {
    return switch (id) {
      ToolId.mergePdf => context.l10n.toolsMergePdf,
      ToolId.splitPdf => context.l10n.toolsSplitPdf,
      ToolId.extractPdf => context.l10n.toolsExtractPdf,
      ToolId.compressPdf => context.l10n.toolsCompressPdf,
      ToolId.pdfToImage => context.l10n.toolsPdfToImage,
      ToolId.imageToPdf => context.l10n.toolsImageToPdf,
      ToolId.rotatePdf => context.l10n.toolsRotatePdf,
      ToolId.protectPdf => context.l10n.toolsProtectPdf,
      ToolId.unlockPdf => context.l10n.toolsUnlockPdf,
      ToolId.watermark => context.l10n.toolsWatermark,
    };
  }

  String description(BuildContext context) {
    return switch (id) {
      ToolId.mergePdf => context.l10n.toolsMergePdfDescription,
      ToolId.splitPdf => context.l10n.toolsSplitPdfDescription,
      ToolId.extractPdf => context.l10n.toolsExtractPdfDescription,
      ToolId.compressPdf => context.l10n.toolsCompressPdfDescription,
      ToolId.pdfToImage => context.l10n.toolsPdfToImageDescription,
      ToolId.imageToPdf => context.l10n.toolsImageToPdfDescription,
      ToolId.rotatePdf => context.l10n.toolsRotatePdfDescription,
      ToolId.protectPdf => context.l10n.toolsProtectPdfDescription,
      ToolId.unlockPdf => context.l10n.toolsUnlockPdfDescription,
      ToolId.watermark => context.l10n.toolsWatermarkDescription,
    };
  }
}

extension ToolCategoryX on ToolCategory {
  String label(BuildContext context) {
    return switch (this) {
      ToolCategory.arrange => context.l10n.toolsCategoryArrange,
      ToolCategory.change => context.l10n.toolsCategoryChange,
      ToolCategory.security => context.l10n.toolsCategorySecurity,
    };
  }
}
