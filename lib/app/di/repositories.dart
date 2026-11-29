import 'package:velin/core/di/injection.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/data/document/document.dart';
import 'package:velin/data/recent/recent.dart';

void registerRepositoryDependencies() {
  getIt.registerLazySingleton<DocumentRepository>(
    () => DocumentRepositoryImpl(),
    dispose: (repository) => (repository as DocumentRepositoryImpl).dispose(),
  );

  getIt.registerLazySingleton<RecentDocumentRepository>(
    () => DriftRecentDocumentRepository(getIt<RecentDatabase>()),
  );

  getIt.registerLazySingleton<ThumbnailRepository>(
    () => FileThumbnailRepository(),
  );
}
