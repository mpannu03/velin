// The 0.5.x-style API is deprecated, but the native one cannot find a window
// that is still hidden during startup on Windows, which is how Velin starts.
// Keep every use of it in this file, so replacing it later is one change.
// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:screen_retriever/screen_retriever.dart'
    show DisplayManager, RectangleToRect;
import 'package:window_manager/legacy.dart';

/// The app's one window. Notifies its listeners whenever the window may have
/// moved, changed size or state, or lost focus.
class AppWindow with ChangeNotifier, WindowListener {
  AppWindow._() {
    windowManager.addListener(this);
  }

  static final AppWindow instance = AppWindow._();

  /// Sets the window up and shows it, after [place] has put it where it
  /// belongs.
  Future<void> show({
    required Size minimumSize,
    required Future<void> Function() place,
  }) async {
    await windowManager.ensureInitialized();

    await windowManager.waitUntilReadyToShow(
      WindowOptions(
        titleBarStyle: TitleBarStyle.hidden,
        windowButtonVisibility: false,
        minimumSize: minimumSize,
      ),
      () async {
        await place();
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }

  /// The usable area of every connected display, in logical pixels.
  List<Rect> displayAreas() => [
    for (final display in DisplayManager.instance.getAll())
      display.workArea.toRect(),
  ];

  Future<Rect> getBounds() => windowManager.getBounds();

  Future<void> setBounds(Rect bounds) => windowManager.setBounds(bounds);

  Future<bool> isMaximized() => windowManager.isMaximized();

  Future<void> maximize() => windowManager.maximize();

  /// Goes back from maximized to the normal size. Not `restore()`, which only
  /// brings back a minimized window on Windows and macOS.
  Future<void> unmaximize() => windowManager.unmaximize();

  Future<bool> isMinimized() => windowManager.isMinimized();

  Future<void> minimize() => windowManager.minimize();

  Future<bool> isFullScreen() => windowManager.isFullScreen();

  Future<void> setFullScreen({required bool enabled}) =>
      windowManager.setFullScreen(enabled);

  Future<void> close() => windowManager.close();

  @override
  void onWindowEvent(String eventName) {
    // A closing window has no state worth reading.
    if (eventName != kWindowEventClose) notifyListeners();
  }
}
