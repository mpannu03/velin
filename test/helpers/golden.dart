import 'package:alchemist/alchemist.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/l10n/app_localizations.dart';
import 'package:velin/shared/theme/theme.dart';

/// The desktop window size goldens are drawn at.
const goldenWindowSize = Size(1280, 800);

/// The system text scales every golden is drawn at.
const _textScales = {'text100': 1.0, 'text150': 1.5};

/// Registers the goldens of one view state: light and dark, each at text
/// scale 1.0 and 1.5, so four images named `<fileName>_<theme>_<scale>`.
///
/// [builder] returns the view under test, built from a hand-made ViewModel
/// and fake Actions; no bloc. It is drawn inside a [Scaffold] the size of
/// [size], with the app's desktop theme and English text.
///
/// [ciDiffThreshold] replaces the CI goldens' tolerance (0.02%, see
/// `test/flutter_test_config.dart`) for this view only. Each use is a named
/// exception: give the measured reason next to it, and never use it to make
/// a real change pass.
void viewGoldenTest(
  String description, {
  required String fileName,
  required ValueGetter<Widget> builder,
  Size size = goldenWindowSize,
  double? ciDiffThreshold,
}) {
  final current = AlchemistConfig.current();
  final ciGoldensConfig = ciDiffThreshold == null
      ? current.ciGoldensConfig
      : current.ciGoldensConfig.copyWith(diffThreshold: ciDiffThreshold);

  final themes = {'light': AppTheme.light, 'dark': AppTheme.dark};
  for (final MapEntry(key: themeName, value: buildTheme) in themes.entries) {
    for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
      AlchemistConfig.runWithConfig<void>(
        config: current.copyWith(
          theme: _desktopTheme(buildTheme),
          ciGoldensConfig: ciGoldensConfig,
        ),
        run: () => goldenTest(
          '$description ($themeName, $scaleName)',
          fileName: '${fileName}_${themeName}_$scaleName',
          textScaleFactor: scale,
          builder: () => _GoldenApp(size: size, child: builder()),
        ),
      );
    }
  }
}

/// [AppTheme] as the desktop app builds it.
///
/// Tests run as Android by default, and `AppTheme` picks its desktop look
/// from the platform. The override is set only while the theme is built and
/// reset at once, before any test runs (flutter_test fails a test that
/// leaves it set). The theme's own `platform` keeps the Material widgets
/// (scrollbars, tooltips) on their desktop behaviour while drawing.
ThemeData _desktopTheme(ThemeData Function() build) {
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  try {
    return build().copyWith(platform: TargetPlatform.linux);
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// The app's English text and a window-sized [Scaffold] around a view;
/// alchemist supplies the theme and a navigator.
class _GoldenApp extends StatelessWidget {
  const _GoldenApp({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Localizations(
      locale: const Locale('en'),
      delegates: AppLocalizations.localizationsDelegates,
      child: SizedBox.fromSize(
        size: size,
        child: Scaffold(body: child),
      ),
    );
  }
}
