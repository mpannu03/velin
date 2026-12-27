import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/settings.dart';

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

void main() {
  late _MockSettingsCubit cubit;
  late bool confirmed;
  late SettingsActions actions;

  setUp(() {
    cubit = _MockSettingsCubit();
    actions = SettingsActions.of(cubit, confirmClear: () async => confirmed);
    when(() => cubit.clearRecents()).thenAnswer((_) async {});
  });

  test('forwards every change to the cubit', () {
    when(() => cubit.setTheme(ThemePreference.dark)).thenAnswer((_) async {});
    when(() => cubit.setOpeningZoom(OpeningZoom.fitWidth))
        .thenAnswer((_) async {});
    when(() => cubit.setRememberRecents(remember: false))
        .thenAnswer((_) async {});

    actions
      ..onThemeChanged(ThemePreference.dark)
      ..onOpeningZoomChanged(OpeningZoom.fitWidth)
      ..onRememberRecentsChanged(false);

    verify(() => cubit.setTheme(ThemePreference.dark)).called(1);
    verify(() => cubit.setOpeningZoom(OpeningZoom.fitWidth)).called(1);
    verify(() => cubit.setRememberRecents(remember: false)).called(1);
  });

  test('clears the recents only when confirmed', () async {
    confirmed = false;
    actions.onClearRecents();
    await pumpEventQueue();
    verifyNever(() => cubit.clearRecents());

    confirmed = true;
    actions.onClearRecents();
    await pumpEventQueue();
    verify(() => cubit.clearRecents()).called(1);
  });
}
