import 'package:velin/core/error/app_failure.dart';

abstract interface class DocumentEngineListener {
  void onReady();

  /// The document could not be opened, or its password dialog was cancelled.
  void onOpenFailed(AppFailure failure);

  void onPageChanged(int? page);

  void onZoomChanged(double zoom);

  void onTextSelected(String text);
}
