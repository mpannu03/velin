import 'package:velin/core/app_info/app_info.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/logging/logging.dart';

import 'blocs.dart';
import 'core.dart';
import 'engine.dart';
import 'repositories.dart';
import 'services.dart';

void configureDependencies({
  required AppLogging logging,
  AppInfo appInfo = AppInfo.unknown,
}) {
  getIt.registerSingleton<AppLogging>(logging);
  getIt.registerSingleton<AppInfo>(appInfo);

  registerCoreDependencies();
  registerEngineDependencies();
  registerRepositoryDependencies();
  registerServiceDependencies();
  registerBlocDependencies();
}
