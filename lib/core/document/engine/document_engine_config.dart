import 'package:flutter/widgets.dart';
import 'package:velin/core/settings/settings.dart';

class DocumentEngineConfig {
  const DocumentEngineConfig({
    this.backgroundColor,
    this.openingZoom = OpeningZoom.comfortable,
    this.zoomStep,
    this.passwordProvider,
    this.initialPageNumber,
  });

  final Color? backgroundColor;

  /// How large the pages are when the document opens.
  final OpeningZoom openingZoom;
  final double? zoomStep;
  final Future<String?> Function()? passwordProvider;
  final int? initialPageNumber;
}
