import 'package:http/http.dart' as http;
import 'package:pdf_manipulator/pdf_manipulator.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/file/file_picker.dart';
import 'package:velin/core/task/task.dart';
import 'package:velin/data/recent/recent.dart';
import 'package:velin/platform/file/file_picker_impl.dart';
import 'package:velin/shared/effects/effects.dart';

void registerCoreDependencies() {
  getIt.registerLazySingleton<DocumentFilePicker>(DocumentFilePickerImpl.new);

  getIt.registerLazySingleton<AppEffectController>(AppEffectController.new);

  getIt.registerLazySingleton<TaskManager>(TaskManager.new);

  getIt.registerLazySingleton<Pdf>(Pdf.new);

  getIt.registerLazySingleton<RecentDatabase>(RecentDatabase.new);

  getIt.registerLazySingleton<http.Client>(http.Client.new);
}
