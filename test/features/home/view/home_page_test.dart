import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/core/recent/recent.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/l10n/app_localizations.dart';

class MockHomeBloc extends MockBloc<HomeEvent, HomeState> implements HomeBloc;

class MockThumbnailRepository extends Mock implements ThumbnailRepository;

void main() {
  final getIt = GetIt.instance;
  late MockHomeBloc bloc;
  late StreamController<HomeState> states;

  setUpAll(() => registerFallbackValue(const HomeStarted()));

  setUp(() {
    bloc = MockHomeBloc();
    states = StreamController<HomeState>();
    whenListen(bloc, states.stream, initialState: const HomeState());
    getIt
      ..registerFactory<HomeBloc>(() => bloc)
      ..registerSingleton<ThumbnailRepository>(MockThumbnailRepository());
  });

  tearDown(() async {
    await states.close();
    await getIt.reset();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(body: HomePage()),
            ),
            GoRoute(path: '/reader', builder: (_, _) => const Text('reader')),
          ],
        ),
      ),
    );
  }

  group('HomePage', () {
    testWidgets('starts the bloc and shows the home view', (tester) async {
      await pumpPage(tester);

      verify(() => bloc.add(const HomeStarted())).called(1);
      expect(
        tester.widget<HomeView>(find.byType(HomeView)).viewModel,
        const HomeViewModel(recentDocuments: []),
      );
    });

    testWidgets('keeps the same actions when the state changes', (
      tester,
    ) async {
      await pumpPage(tester);
      final before = tester.widget<HomeView>(find.byType(HomeView));

      states.add(const HomeState(isOpening: true));
      await tester.pump();
      final after = tester.widget<HomeView>(find.byType(HomeView));

      expect(after.viewModel.isOpening, isTrue);
      expect(after.actions, same(before.actions));
    });

    testWidgets('goes to the reader once a document is opened', (tester) async {
      await pumpPage(tester);

      states.add(const HomeState(openToken: 1));
      await tester.pumpAndSettle();

      expect(find.text('reader'), findsOneWidget);
    });
  });
}
