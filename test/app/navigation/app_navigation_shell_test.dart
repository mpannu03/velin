import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:velin/app/navigation/app_navigation_shell.dart';
import 'package:velin/core/document/document.dart';
import 'package:velin/features/reader/reader.dart';
import 'package:velin/l10n/app_localizations.dart';

class MockReaderBloc extends MockBloc<ReaderEvent, ReaderState>
    implements ReaderBloc;

/// The desktop frame with and without the in-window app menu.
const _desktop = TargetPlatformVariant({
  TargetPlatform.windows,
  TargetPlatform.macOS,
});

void main() {
  final document = Document(
    path: '/home/ada/Quarterly report.pdf',
    type: DocumentType.pdf,
  );

  late MockReaderBloc bloc;
  late StreamController<ReaderState> states;

  setUpAll(() => registerFallbackValue(const ReaderStarted()));

  setUp(() {
    // The window controls ask the window whether it is maximized.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('window_manager'),
          (_) async => false,
        );
    bloc = MockReaderBloc();
    states = StreamController<ReaderState>.broadcast();
    addTearDown(states.close);
    whenListen(
      bloc,
      states.stream,
      initialState: ReaderLoaded(
        documents: [document],
        selectedDocument: document,
      ),
    );
  });

  StatefulShellBranch branch(String path, String content) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: (_, _) => Text(content))],
      );

  Future<void> pumpShell(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => Scaffold(
            body: BlocProvider<ReaderBloc>.value(
              value: bloc,
              child: AppNavigationShell(navigationShell: navigationShell),
            ),
          ),
          branches: [
            branch('/', 'Home content'),
            branch('/reader', 'Reader content'),
            branch('/tools', 'Tools content'),
            branch('/settings', 'Settings content'),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the side rail switches between Home and Tools', (tester) async {
    await pumpShell(tester);
    expect(find.text('Home content'), findsOneWidget);
    expect(find.text('Reader'), findsNothing);

    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    expect(find.text('Tools content'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Home content'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('a document tab opens the reader on that document', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.text('Quarterly report'));
    await tester.pumpAndSettle();

    expect(find.text('Reader content'), findsOneWidget);
    verify(() => bloc.add(any(that: isA<ReaderDocumentSelected>()))).called(1);
  }, variant: _desktop);

  testWidgets('closing the last document while reading goes Home', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.text('Quarterly report'));
    await tester.pumpAndSettle();

    states.add(ReaderLoaded.empty());
    await tester.pumpAndSettle();

    expect(find.text('Home content'), findsOneWidget);
    expect(find.text('Reader content'), findsNothing);
  }, variant: _desktop);

  testWidgets('closing the last document elsewhere stays there', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();

    states.add(ReaderLoaded.empty());
    await tester.pumpAndSettle();

    expect(find.text('Tools content'), findsOneWidget);
  }, variant: _desktop);
}
