import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/l10n/app_localizations.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/theme/theme.dart';

import '../../helpers/fake_page_previews.dart';

class _MockFilePicker extends Mock implements DocumentFilePicker {}

class _MockTaskManager extends Mock implements TaskManager {}

class _MockEffects extends Mock implements AppEffectController {}

class _MockAddWatermarkEngine extends Mock implements AddWatermarkEngine {}

class _MockCompressPdfEngine extends Mock implements CompressPdfEngine {}

class _MockDecryptPdfEngine extends Mock implements DecryptPdfEngine {}

class _MockEncryptPdfEngine extends Mock implements EncryptPdfEngine {}

class _MockExtractPdfEngine extends Mock implements ExtractPdfEngine {}

class _MockMergePdfEngine extends Mock implements MergePdfEngine {}

class _MockPdfToImageEngine extends Mock implements PdfToImageEngine {}

class _MockRotatePdfEngine extends Mock implements RotatePdfEngine {}

class _MockSplitPdfEngine extends Mock implements SplitPdfEngine {}

const _file = '/docs/A quarterly report with a rather long name.pdf';

/// Each tool page with its real cubit, started with a file as it is from the
/// reader's Tools panel.
final Map<String, Widget Function()> _pages = {
  'add_watermark': () => const AddWatermarkPage(initialFile: _file),
  'compress_pdf': () => const CompressPdfPage(initialFile: _file),
  'decrypt_pdf': () => const DecryptPdfPage(initialFile: _file),
  'encrypt_pdf': () => const EncryptPdfPage(initialFile: _file),
  'extract_pdf': () => const ExtractPdfPage(initialFile: _file),
  'merge_pdf': () => const MergePdfPage(initialFile: _file),
  'pdf_to_image': () => const PdfToImagePage(initialFile: _file),
  'rotate_pdf': () => const RotatePdfPage(initialFile: _file),
  'split_pdf': () => const SplitPdfPage(initialFile: _file),
};

void main() {
  setUp(() {
    final filePicker = _MockFilePicker();
    final taskManager = _MockTaskManager();
    final effects = _MockEffects();

    // The global test setup may have registered a renderer without previews.
    getIt
      ..allowReassignment = true
      ..registerSingleton<PagePreviewRenderer>(
        FakePagePreviews(const {_file: 30}),
      )
      ..registerFactory(
        () => AddWatermarkCubit(
          filePicker: filePicker,
          addWatermarkEngine: _MockAddWatermarkEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => CompressPdfCubit(
          filePicker: filePicker,
          compressPdfEngine: _MockCompressPdfEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => DecryptPdfCubit(
          filePicker: filePicker,
          decryptPdfEngine: _MockDecryptPdfEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => EncryptPdfCubit(
          filePicker: filePicker,
          encryptPdfEngine: _MockEncryptPdfEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => ExtractPdfCubit(
          filePicker: filePicker,
          extractPdfEngine: _MockExtractPdfEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => MergePdfCubit(
          filePicker: filePicker,
          mergePdfEngine: _MockMergePdfEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => PdfToImageCubit(
          filePicker: filePicker,
          pdfToImageEngine: _MockPdfToImageEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => RotatePdfCubit(
          filePicker: filePicker,
          rotatePdfEngine: _MockRotatePdfEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      )
      ..registerFactory(
        () => SplitPdfCubit(
          filePicker: filePicker,
          splitPdfEngine: _MockSplitPdfEngine(),
          taskManager: taskManager,
          appEffectController: effects,
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
    getIt.allowReassignment = false;
  });

  for (final MapEntry(key: name, value: page) in _pages.entries) {
    testWidgets('$name starts with the given file and fits the smallest window '
        'at large text', (tester) async {
      // The app's minimum window (720 x 480) without rail and title bar.
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(656, 434);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 1.5,
            child: Scaffold(body: page()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // An overflow fails the test by itself.
      expect(find.textContaining('A quarterly report'), findsWidgets);
      expect(find.byType(PageThumbnail), findsWidgets);
    }, variant: const TargetPlatformVariant({TargetPlatform.windows}));
  }
}
