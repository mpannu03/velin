import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/result/result.dart';
import 'package:velin/core/settings/settings.dart';
import 'package:velin/features/settings/settings.dart';
import 'package:velin/services/recent/recent.dart';
import 'package:velin/shared/effects/effects.dart';

import '../../../helpers/golden.dart';
import '../../../helpers/helpers.dart';

class _MockRecentDocumentService extends Mock implements RecentDocumentService;

/// The page uses its desktop layout there.
const _desktop = TargetPlatformVariant({TargetPlatform.linux});

void main() {
  late FakeSettingsRepository repository;
  late _MockRecentDocumentService recents;

  setUp(() {
    repository = FakeSettingsRepository();
    recents = _MockRecentDocumentService();
    when(() => recents.clear()).thenAnswer((_) async => const Success(null));
    getIt.registerFactory<SettingsCubit>(
      () => SettingsCubit(
        repository: repository,
        recentDocumentService: recents,
        appEffectController: AppEffectController(),
      ),
    );
  });

  tearDown(getIt.reset);

  testWidgets('applies each choice at once', variant: _desktop, (tester) async {
    await pumpApp(tester, const SettingsPage());

    await tester.tap(find.text('Dark'));
    await tester.tap(find.text('Whole page'));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(
      repository.current,
      const AppSettings(
        theme: ThemePreference.dark,
        openingZoom: OpeningZoom.wholePage,
        rememberRecents: false,
      ),
    );
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.textContaining('Nothing new is remembered.'), findsOneWidget);
    expect(
      find.text('You see one full page without scrolling.'),
      findsOneWidget,
    );
  });

  testWidgets('asks before clearing the recents', variant: _desktop, (
    tester,
  ) async {
    tester.view.physicalSize = goldenWindowSize * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
    await pumpApp(tester, const SettingsPage());

    await tester.tap(find.text('Clear…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => recents.clear());

    await tester.tap(find.text('Clear…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    verify(() => recents.clear()).called(1);
  });
}
