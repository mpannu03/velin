import 'package:http/http.dart' as http;
import 'package:velin/app/commands/commands.dart';
import 'package:velin/app/navigation/app_router.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/engine/rendering/rendering.dart';
import 'package:velin/platform/logging/logging.dart';
import 'package:velin/platform/window/app_window.dart';
import 'package:velin/services/dictionary/dictionary.dart';
import 'package:velin/services/document/document.dart';
import 'package:velin/services/recent/recent.dart';
import 'package:velin/services/task/task.dart';
import 'package:velin/shared/effects/effects.dart';

void registerServiceDependencies() {
  getIt.registerLazySingleton<TaskManager>(TaskManager.new);

  getIt.registerLazySingleton<DocumentService>(
    () => DocumentServiceImpl(
      filePicker: getIt<DocumentFilePicker>(),
      documentRepository: getIt<DocumentRepository>(),
    ),
  );

  getIt.registerLazySingleton<RecentDocumentService>(
    () => RecentDocumentService(
      repository: getIt<RecentDocumentRepository>(),
      thumbnailRepository: getIt<ThumbnailRepository>(),
      pageRenderer: getIt<PdfPageRenderer>(),
      settings: getIt<SettingsRepository>(),
    ),
  );

  getIt.registerLazySingleton<DictionaryService>(
    () => WiktionaryService(client: getIt<http.Client>()),
  );

  getIt.registerLazySingleton<AppCommandHandler>(
    () => AppCommandHandler(
      documentService: getIt<DocumentService>(),
      appEffectController: getIt<AppEffectController>(),
      navigate: AppRouter.router.go,
      window: AppWindow.instance,
      logDirectory: getIt<AppLogging>().logDirectory,
    ),
  );
}
