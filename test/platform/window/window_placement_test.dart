import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:velin/platform/window/app_window.dart';
import 'package:velin/platform/window/window_placement.dart';

class MockAppWindow extends Mock implements AppWindow;

void main() {
  setUpAll(() {
    registerFallbackValue(Rect.zero);
    registerFallbackValue(() {});
  });

  const placement = WindowPlacement(
    bounds: Rect.fromLTWH(100, 80, 1200, 800),
    isMaximized: true,
  );

  const screen = Rect.fromLTWH(0, 0, 1920, 1040);

  group('WindowPlacement', () {
    test('round-trips through JSON', () {
      expect(WindowPlacement.fromJson(placement.toJson()), placement);
    });

    test('rejects malformed data', () {
      expect(WindowPlacement.fromJson(null), isNull);
      expect(WindowPlacement.fromJson('nope'), isNull);
      expect(WindowPlacement.fromJson({'x': 1, 'y': 2}), isNull);
      expect(
        WindowPlacement.fromJson({'x': 0, 'y': 0, 'width': 0, 'height': 10}),
        isNull,
      );
    });

    test('is visible when enough of it is on a display', () {
      expect(placement.isVisibleOn([screen]), isTrue);
    });

    test('is not visible when its display is gone', () {
      const onUnpluggedMonitor = WindowPlacement(
        bounds: Rect.fromLTWH(2200, 100, 1200, 800),
        isMaximized: false,
      );

      expect(onUnpluggedMonitor.isVisibleOn([screen]), isFalse);
    });

    test('is not visible when only a sliver is on screen', () {
      const sliver = WindowPlacement(
        bounds: Rect.fromLTWH(1900, 100, 1200, 800),
        isMaximized: false,
      );

      expect(sliver.isVisibleOn([screen]), isFalse);
    });
  });

  group('WindowPlacementStore', () {
    late Directory tempDir;
    late WindowPlacementStore store;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('velin_window_');
      store = WindowPlacementStore(File(p.join(tempDir.path, 'window.json')));
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    test('loads what it saved', () async {
      await store.save(placement);

      expect(await store.load(), placement);
    });

    test('loads nothing when there is no file', () async {
      expect(await store.load(), isNull);
    });

    test('loads nothing from a corrupt file', () async {
      store.file.writeAsStringSync('{not json');

      expect(await store.load(), isNull);
    });
  });

  group('WindowPlacementKeeper', () {
    late Directory tempDir;
    late WindowPlacementStore store;
    late MockAppWindow window;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('velin_window_');
      store = WindowPlacementStore(File(p.join(tempDir.path, 'window.json')));
      window = MockAppWindow();

      when(() => window.setBounds(any())).thenAnswer((_) async {});
      when(() => window.maximize()).thenAnswer((_) async {});
      when(() => window.isMaximized()).thenAnswer((_) async => false);
      when(() => window.isFullScreen()).thenAnswer((_) async => false);
      when(() => window.isMinimized()).thenAnswer((_) async => false);
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    WindowPlacementKeeper buildKeeper({List<Rect> displays = const [screen]}) {
      when(() => window.displayAreas()).thenReturn(displays);
      return WindowPlacementKeeper(
        store: store,
        window: window,
        saveDelay: Duration.zero,
      );
    }

    /// Tells the restored keeper that the window changed.
    void windowChanged({int times = 1}) {
      final listener =
          verify(() => window.addListener(captureAny())).captured.single
              as VoidCallback;
      for (var i = 0; i < times; i++) {
        listener();
      }
    }

    /// Waits until the store holds [expected], failing after two seconds.
    ///
    /// The keeper saves asynchronously to a real file, so how long that takes
    /// depends on the machine; a fixed delay made these tests flaky under load.
    Future<void> expectSaved(WindowPlacement expected) async {
      final deadline = DateTime.now().add(const Duration(seconds: 2));
      WindowPlacement? saved;
      while (DateTime.now().isBefore(deadline)) {
        saved = await store.load();
        if (saved == expected) return;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(saved, expected);
    }

    test('restores the saved bounds and maximized state', () async {
      await store.save(placement);

      await buildKeeper().restore();

      verify(() => window.setBounds(placement.bounds)).called(1);
      verify(() => window.maximize()).called(1);
    });

    test(
      'keeps the default placement when the saved one is off-screen',
      () async {
        await store.save(placement);

        await buildKeeper(displays: const [Rect.fromLTWH(-3000, 0, 1920, 1040)])
            .restore();

        verifyNever(() => window.setBounds(any()));
        verifyNever(() => window.maximize());
      },
    );

    test('saves the bounds after the window is moved', () async {
      const moved = Rect.fromLTWH(50, 60, 1000, 700);
      when(() => window.getBounds()).thenAnswer((_) async => moved);

      final keeper = buildKeeper();
      await keeper.restore();
      windowChanged();

      await expectSaved(
        const WindowPlacement(bounds: moved, isMaximized: false),
      );
      keeper.dispose();
    });

    test('saves once for a burst of changes', () async {
      const moved = Rect.fromLTWH(10, 20, 900, 600);
      when(() => window.getBounds()).thenAnswer((_) async => moved);

      final keeper = buildKeeper();
      await keeper.restore();
      windowChanged(times: 3);

      await expectSaved(
        const WindowPlacement(bounds: moved, isMaximized: false),
      );
      verify(() => window.getBounds()).called(1);
      keeper.dispose();
    });

    test('keeps the saved bounds when the window is already gone', () async {
      final read = Completer<void>();
      when(() => window.getBounds()).thenAnswer((_) async {
        read.complete();
        return Rect.zero;
      });

      final keeper = buildKeeper();
      await keeper.restore();
      windowChanged();
      await read.future;
      await pumpEventQueue();

      expect(await store.load(), isNull);
      keeper.dispose();
    });

    test('keeps the normal bounds when maximized', () async {
      await store.save(
        const WindowPlacement(bounds: screen, isMaximized: false),
      );
      final keeper = buildKeeper();
      await keeper.restore();

      when(() => window.isMaximized()).thenAnswer((_) async => true);
      windowChanged();

      await expectSaved(
        const WindowPlacement(bounds: screen, isMaximized: true),
      );
      verifyNever(() => window.getBounds());
      keeper.dispose();
    });

    test('does not save full-screen bounds', () async {
      // Completes when the keeper's save has checked for full screen, after
      // which it returns without writing.
      final checked = Completer<void>();
      when(() => window.isFullScreen()).thenAnswer((_) async {
        checked.complete();
        return true;
      });

      final keeper = buildKeeper();
      await keeper.restore();
      windowChanged();
      await checked.future;

      expect(await store.load(), isNull);
      keeper.dispose();
    });
  });
}
