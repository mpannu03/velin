import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/settings.dart';
import 'package:velin/services/recent/recent.dart';
import 'package:velin/shared/effects/effects.dart';

import '../../../helpers/helpers.dart';

class _MockRecentDocumentService extends Mock implements RecentDocumentService;

class _MockAppEffectController extends Mock implements AppEffectController;

void main() {
  late FakeSettingsRepository repository;
  late _MockRecentDocumentService recents;
  late _MockAppEffectController effects;
  late SettingsCubit cubit;

  setUp(() {
    repository = FakeSettingsRepository(
      const AppSettings(theme: ThemePreference.light),
    );
    recents = _MockRecentDocumentService();
    effects = _MockAppEffectController();
    cubit = SettingsCubit(
      repository: repository,
      recentDocumentService: recents,
      appEffectController: effects,
    );
    addTearDown(cubit.close);
  });

  test('starts with the stored settings', () {
    expect(cubit.state.settings, repository.current);
  });

  test('each change is saved, shown and leaves the others alone', () async {
    await cubit.setTheme(ThemePreference.dark);
    await cubit.setOpeningZoom(OpeningZoom.fitWidth);
    await cubit.setRememberRecents(remember: false);

    const expected = AppSettings(
      theme: ThemePreference.dark,
      openingZoom: OpeningZoom.fitWidth,
      rememberRecents: false,
    );
    expect(repository.current, expected);
    expect(cubit.state.settings, expected);
  });

  test('reports a change that could not be stored', () async {
    const failure = FileAccessDeniedFailure();
    repository.saveResult = const Failure(failure);

    await cubit.setTheme(ThemePreference.dark);

    verify(() => effects.notifyFailure(failure)).called(1);
    expect(cubit.state.settings.theme, ThemePreference.dark);
  });

  test('clears the recents once, however often it is asked', () async {
    final cleared = Completer<Result<void>>();
    when(() => recents.clear()).thenAnswer((_) => cleared.future);

    final first = cubit.clearRecents();
    await cubit.clearRecents();
    expect(cubit.state.isClearingRecents, isTrue);

    cleared.complete(const Success(null));
    await first;

    expect(cubit.state.isClearingRecents, isFalse);
    verify(() => recents.clear()).called(1);
  });

  test('reports recents that could not be cleared', () async {
    const failure = FileAccessDeniedFailure();
    when(() => recents.clear()).thenAnswer((_) async => const Failure(failure));

    await cubit.clearRecents();

    verify(() => effects.notifyFailure(failure)).called(1);
    expect(cubit.state.isClearingRecents, isFalse);
  });

  test('may be closed while clearing', () async {
    final cleared = Completer<Result<void>>();
    when(() => recents.clear()).thenAnswer((_) => cleared.future);

    final clearing = cubit.clearRecents();
    await cubit.close();
    cleared.complete(const Success(null));

    await expectLater(clearing, completes);
  });
}
