import 'package:velin/app/di/blocs.dart';
import 'package:velin/app/di/core.dart';
import 'package:velin/app/di/engine.dart';
import 'package:velin/app/di/repositories.dart';
import 'package:velin/app/di/services.dart';
import 'package:velin/core/app_info/app_info.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/platform/logging/logging.dart';

void configureDependencies({
  required AppLogging logging,
  required SettingsRepository settings,
  AppInfo appInfo = AppInfo.unknown,
}) {
  getIt.registerSingleton<AppLogging>(logging);
  getIt.registerSingleton<AppInfo>(appInfo);
  getIt.registerSingleton<SettingsRepository>(settings);

  registerCoreDependencies();
  registerEngineDependencies();
  registerRepositoryDependencies();
  registerServiceDependencies();
  registerBlocDependencies();
}
