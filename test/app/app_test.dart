import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/app/app.dart';
import 'package:velin/app/commands/commands.dart';
import 'package:velin/core/app_info/app_info.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/features/reader/reader.dart';
import 'package:velin/shared/effects/effects.dart';

import '../helpers/helpers.dart';

class _MockHomeBloc extends MockBloc<HomeEvent, HomeState> implements HomeBloc;

class _MockReaderBloc extends MockBloc<ReaderEvent, ReaderState>
    implements ReaderBloc;

class _MockThumbnailRepository extends Mock implements ThumbnailRepository;

class _MockAppCommandHandler extends Mock implements AppCommandHandler;

void main() {
  tearDown(getIt.reset);

  testWidgets('starts in the chosen theme and follows a change', (
    tester,
  ) async {
    final settings = FakeSettingsRepository(
      const AppSettings(theme: ThemePreference.dark),
    );
    final home = _MockHomeBloc();
    final reader = _MockReaderBloc();
    when(() => home.state).thenReturn(const HomeState());
    when(() => reader.state).thenReturn(ReaderLoaded.empty());
    getIt
      ..registerSingleton<SettingsRepository>(settings)
      ..registerSingleton<HomeBloc>(home)
      ..registerSingleton<ReaderBloc>(reader)
      ..registerSingleton<ThumbnailRepository>(_MockThumbnailRepository())
      ..registerSingleton<AppCommandHandler>(_MockAppCommandHandler())
      ..registerSingleton<AppInfo>(AppInfo.unknown)
      ..registerSingleton<AppEffectController>(AppEffectController());
    ThemeMode? themeMode() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

    await tester.pumpWidget(const VelinApp());
    expect(themeMode(), ThemeMode.dark);

    await settings.save(const AppSettings(theme: ThemePreference.light));
    await tester.pumpAndSettle();
    expect(themeMode(), ThemeMode.light);

    await settings.save(const AppSettings());
    await tester.pumpAndSettle();
    expect(themeMode(), ThemeMode.system);
  });
}
