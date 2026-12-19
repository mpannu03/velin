import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/error/app_failure.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/engine/rendering/rendering.dart';

/// The share of pixels a CI golden may differ by and still pass: 0.02%,
/// about 200 pixels of a 1280x800 window.
///
/// Windows, macOS and Linux round the width of text with fractional
/// letter spacing differently, leaving 1px slivers at the edge of a text
/// block (up to about 65 pixels seen). A real regression changes thousands
/// of pixels. Raise it only with a measured reason, never to pass a test.
const _ciDiffThreshold = 0.0002;

/// Runs around every test file.
///
/// Configures alchemist golden tests (see `test/helpers/golden.dart`).
///
/// Widget tests never load pdfium, so file pickers that preview the
/// selected PDF get a renderer that reports "no preview" right away. Tests
/// that need a real or scripted renderer register their own first.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    if (!getIt.isRegistered<PdfPageRenderer>()) {
      getIt.registerSingleton<PdfPageRenderer>(NoPreviewPageRenderer());
    }
  });

  // Golden tests compare only the committed, platform-independent CI
  // goldens. Readable platform goldens are git-ignored, so they are drawn
  // only by `--update-goldens` on a developer's machine, for review;
  // comparing them would fail on any fresh clone.
  final isCi = Platform.environment.containsKey('CI');
  await AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(
        enabled: autoUpdateGoldenFiles && !isCi,
      ),
      ciGoldensConfig: const CiGoldensConfig(diffThreshold: _ciDiffThreshold),
    ),
    run: testMain,
  );
}

class NoPreviewPageRenderer extends PdfPageRenderer {
  @override
  Future<Result<PdfPreviewDocument>> openPreview(String path) async {
    return Failure(FileNotFoundFailure(path: path));
  }
}
