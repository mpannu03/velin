import 'package:material_ui/material_ui.dart';
import 'package:velin/app/commands/commands.dart';
import 'package:velin/app/navigation/navigation.dart';
import 'package:velin/core/app_info/app_info.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/l10n/app_localizations.dart';
import 'package:velin/shared/effects/effects.dart';
import 'package:velin/shared/theme/theme.dart';

class VelinApp extends StatelessWidget {
  const VelinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = getIt<SettingsRepository>();

    return StreamBuilder(
      stream: settings.changes.map((settings) => settings.theme).distinct(),
      initialData: settings.current.theme,
      builder: (context, theme) => _buildApp(_themeMode(theme.requireData)),
    );
  }

  static ThemeMode _themeMode(ThemePreference theme) => switch (theme) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  Widget _buildApp(ThemeMode themeMode) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: AppRouter.router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => AppCommandScope(
        handler: getIt<AppCommandHandler>(),
        appInfo: getIt<AppInfo>(),
        navigatorKey: AppRouter.rootNavigatorKey,
        child: AppEffectListener(
          controller: getIt<AppEffectController>(),
          navigatorKey: AppRouter.rootNavigatorKey,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
