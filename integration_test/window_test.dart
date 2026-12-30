// Listens on the same deprecated bridge AppWindow is built on; see the note
// there.
// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:velin/platform/window/app_window.dart';
import 'package:window_manager/legacy.dart';

import 'helpers/velin_app.dart';

/// [AppWindow] on the real window; its unit-tested users only see a mock.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the window moves, maximizes and goes full screen, and comes back',
    (tester) async {
      await startVelin(tester);

      final window = AppWindow.instance;
      var changes = 0;
      void onChange() => changes++;
      window.addListener(onChange);
      addTearDown(() => window.removeListener(onChange));

      final area = window.displayAreas().first;
      final bounds = Rect.fromLTWH(area.left + 40, area.top + 40, 900, 600);

      Future<void> waitFor(Future<bool> Function() check, String what) async {
        final end = DateTime.now().add(const Duration(seconds: 10));
        while (DateTime.now().isBefore(end)) {
          await tester.pump(const Duration(milliseconds: 100));
          if (await check()) return;
        }
        fail('Timed out waiting until $what');
      }

      Future<bool> isAtBounds() async {
        final now = await window.getBounds();
        return (now.topLeft - bounds.topLeft).distance < 2 &&
            (now.bottomRight - bounds.bottomRight).distance < 2;
      }

      await window.show(
        minimumSize: const Size(720, 480),
        place: () => window.setBounds(bounds),
      );
      await waitFor(isAtBounds, 'the window is where it was put');
      expect(changes, greaterThan(0));

      await window.maximize();
      await waitFor(window.isMaximized, 'the window is maximized');

      await window.unmaximize();
      await waitFor(
        () async => !await window.isMaximized() && await isAtBounds(),
        'the window is back from maximized',
      );

      // macOS reports full screen as soon as its animation starts, but
      // ignores a request to leave until it ends, which is when this fires.
      final fullScreen = _FullScreenListener();
      windowManager.addListener(fullScreen);
      addTearDown(() => windowManager.removeListener(fullScreen));

      await window.setFullScreen(enabled: true);
      await waitFor(
        () async => fullScreen.entered && await window.isFullScreen(),
        'the window is full screen',
      );

      await window.setFullScreen(enabled: false);
      await waitFor(
        () async => !await window.isFullScreen() && await isAtBounds(),
        'the window is back from full screen',
      );
    },
    // CI runs Linux under Xvfb, which has no window manager to maximize.
    skip: Platform.isLinux,
  );
}

class _FullScreenListener with WindowListener {
  bool entered = false;

  @override
  void onWindowEnterFullScreen() => entered = true;
}
