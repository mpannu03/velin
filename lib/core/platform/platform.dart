import 'package:flutter/foundation.dart';

enum AppPlatform { mobile, desktop }

/// The platform family the app runs on.
AppPlatform get appPlatform => appPlatformOf(defaultTargetPlatform);

/// The platform family of [platform]. Widgets pass
/// `Theme.of(context).platform`, so a theme (or a test) can choose it.
AppPlatform appPlatformOf(TargetPlatform platform) {
  switch (platform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return AppPlatform.mobile;

    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
    case TargetPlatform.fuchsia:
      return AppPlatform.desktop;
  }
}
