import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:velin/app/app.dart';
import 'package:velin/app/di/configure_dependencies.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/data/recent/recent.dart';
import 'package:velin/data/settings/settings.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/data/pdf_image_to_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/domain/domain.dart';
import 'package:velin/l10n/app_localizations_en.dart';
import 'package:velin/platform/logging/logging.dart';
import 'package:window_manager/window_manager.dart';

/// English strings, to find widgets the way a user reads them.
final l10n = AppLocalizationsEn();

/// A running Velin with everything it stores redirected into [root].
class VelinTestApp {
  VelinTestApp._(this.root, this.filePicker);

  /// Temporary folder standing in for the app-support, documents and temp
  /// folders, deleted after the test. The user's real data is never touched.
  final Directory root;

  /// Answers the native "choose file" dialogs, which a test can't click.
  final FakeFilePicker filePicker;

  /// Creates a PDF in [root] with [pageCount] portrait pages.
  Future<File> createSamplePdf({int pageCount = 3}) async {
    final image = File(p.join(root.path, 'page.png'))
      ..writeAsBytesSync(
        img.encodePng(img.Image(width: 600, height: 800, numChannels: 4)),
      );
    final pdf = File(p.join(root.path, 'sample.pdf'));
    await const PdfImageToPdfEngine().convert(
      input: ImageToPdfInput(images: List.filled(pageCount, image)),
      outputFile: pdf,
    );
    return pdf;
  }
}

/// Starts Velin the way `main.dart` does, minus window placement, with
/// storage in a temporary folder and native file dialogs faked.
Future<VelinTestApp> startVelin(WidgetTester tester) async {
  final root = Directory.systemTemp.createTempSync('velin_e2e_');
  PathProviderPlatform.instance = _TempPathProvider(root.path);

  await windowManager.ensureInitialized();
  await pdfrxFlutterInitialize();

  final logging = await AppLogging.initialize(
    directory: Directory(p.join(root.path, 'logs')),
    logToConsole: false,
  );

  await getIt.reset();
  configureDependencies(
    logging: logging,
    settings: await FileSettingsRepository.load(
      baseDirectory: () async => root,
    ),
  );

  final filePicker = FakeFilePicker();
  await getIt.unregister<DocumentFilePicker>();
  getIt.registerSingleton<DocumentFilePicker>(filePicker);

  addTearDown(() async {
    // Unmount first so open documents and viewers release their files,
    // then close the database: Windows can't delete files still open.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    if (getIt.isRegistered<RecentDatabase>()) {
      await getIt<RecentDatabase>().close();
    }
    await getIt.reset();
    await logging.dispose();
    root.deleteSync(recursive: true);
  });

  await tester.pumpWidget(const VelinApp());
  await tester.pump();

  return VelinTestApp._(root, filePicker);
}

/// Pumps frames until [finder] matches, failing after [timeout].
///
/// The PDF viewer animates and loads pages in the background, so
/// `pumpAndSettle` may never settle; waiting for what the user would see
/// is also what the test means.
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out after $timeout waiting for $finder');
}

/// Pumps frames until [condition] is true, failing after [timeout].
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String description,
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (condition()) return;
  }
  throw TestFailure('Timed out after $timeout waiting until $description');
}

/// Native file dialogs, answered with whatever the test sets.
class FakeFilePicker implements DocumentFilePicker {
  /// Returned by the next "choose file" dialogs; `null` means cancelled.
  String? nextFile;

  @override
  Future<Result<String?>> pickFile({
    required List<String> allowedExtensions,
  }) async => Success(nextFile);

  @override
  Future<Result<List<String>>> pickFiles({
    required List<String> allowedExtensions,
  }) async => Success([?nextFile]);

  @override
  Future<Result<String?>> pickDirectory() async => const Success(null);
}

class _TempPathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TempPathProvider(this.root);

  final String root;

  String _dir(String name) =>
      (Directory(p.join(root, name))..createSync(recursive: true)).path;

  @override
  Future<String?> getApplicationSupportPath() async => _dir('support');

  @override
  Future<String?> getApplicationDocumentsPath() async => _dir('documents');

  @override
  Future<String?> getApplicationCachePath() async => _dir('cache');

  @override
  Future<String?> getTemporaryPath() async => _dir('temp');

  @override
  Future<String?> getDownloadsPath() async => _dir('downloads');
}
