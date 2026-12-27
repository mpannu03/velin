@Tags(['screenshots'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velin/app/navigation/app_navigation.dart';
import 'package:velin/app/navigation/desktop_navigation.dart';
import 'package:velin/app/shell/desktop_shell.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/features/document_workspace/document_workspace.dart';
import 'package:velin/features/home/home.dart';
import 'package:velin/features/reader/reader.dart';
import 'package:velin/features/tools/models/tool_task_handle.dart';
import 'package:velin/features/tools/tools.dart';
import 'package:velin/l10n/app_localizations.dart';
import 'package:velin/services/dictionary/dictionary.dart';
import 'package:velin/shared/theme/theme.dart';

import '../helpers/fake_page_previews.dart';
import 'sample_library.dart';

/// The README's images: Velin's real screens and window frame with sample
/// books, in light and dark. See `dart_test.yaml` for how to run it.

const _window = Size(1280, 800);

/// Tall enough for every tool.
const _toolsWindow = Size(1280, 916);
const _margin = EdgeInsets.fromLTRB(40, 28, 40, 52);
const _pixelRatio = 1.5;

final GlobalKey _boundary = GlobalKey();

Future<void> _loadFonts() async {
  Future<void> load(String family, Iterable<Future<ByteData>> files) {
    final loader = FontLoader(family);
    files.forEach(loader.addFont);
    return loader.load();
  }

  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    await load(entry['family'] as String, [
      for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>())
        rootBundle.load(font['asset'] as String),
    ]);
  }

  Future<ByteData> system(String file) async =>
      ByteData.sublistView(await File('C:/Windows/Fonts/$file').readAsBytes());
  await load('Segoe UI', [
    for (final f in [
      'segoeui.ttf',
      'seguisb.ttf',
      'segoeuib.ttf',
      'segoeuii.ttf',
    ])
      system(f),
  ]);
  await load('Georgia', [system('georgia.ttf'), system('georgiab.ttf')]);
}

Widget _shell(AppNavigationItem section, Widget child) => DesktopShell(
  tabs: ReaderDocumentTabs(
    documents: [for (final book in sampleBooks.take(3)) book.document],
    selectedDocument: section == AppNavigationItem.reader
        ? sampleBooks.first.document
        : null,
    onDocumentSelected: (_) {},
    onDocumentClosed: (_) {},
    onOpenDocument: () {},
  ),
  navigation: DesktopNavigation(selectedItem: section, onItemSelected: (_) {}),
  child: child,
);

Widget _home(Map<String, File> covers) => _shell(
  AppNavigationItem.home,
  HomeView(
    viewModel: HomeViewModel(
      recentDocuments: [for (final book in sampleBooks) book.recent],
    ),
    actions: HomeActions(
      onRecentDocumentSelected: (_) {},
      onOpenDocument: () {},
      onBrowseTools: () {},
      onToolSelected: (_) {},
      thumbnailLoader: (path) => Future.value(covers[path]),
    ),
  ),
);

Widget _reader() => _shell(
  AppNavigationItem.reader,
  DocumentWorkspaceView(
    viewModel: const DocumentWorkspaceViewModel(
      currentPage: 7,
      pageCount: 392,
      currentZoom: 1.25,
      selectedPanel: WorkspacePanel.dictionary,
      capabilities: DocumentEngineCapabilities(
        search: true,
        bookmarks: true,
        comments: true,
      ),
      searchState: SearchState(),
      bookmarks: [],
      annotations: [],
      dictionaryState: DictionaryState(
        query: 'acknowledged',
        result: DictionaryEntry(
          word: 'acknowledged',
          languages: [
            DictionaryLanguage(
              code: 'en',
              name: 'English',
              partsOfSpeech: [
                DictionaryPartOfSpeech(
                  name: 'Adjective',
                  definitions: [
                    DictionaryDefinition(
                      definition: 'Generally accepted, recognized or admitted.',
                      examples: ['She is an acknowledged expert.'],
                    ),
                  ],
                ),
                DictionaryPartOfSpeech(
                  name: 'Verb',
                  definitions: [
                    DictionaryDefinition(
                      definition:
                          'Simple past and past participle of acknowledge.',
                      examples: [],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: DocumentWorkspaceActions(
      zoomIn: () {},
      zoomOut: () {},
      fitWidth: () {},
      fitPage: () {},
      previousPage: () {},
      nextPage: () {},
      onGotoPage: (_) {},
      onToolSelected: (_) {},
      onPanelSelected: (_) {},
      onPanelClosed: () {},
      onTextSearch: (_, _) {},
      onClearSearch: () {},
      onTextSearchResultSelected: (_) {},
      onBookmarkSelected: (_) {},
      onAnnotationSelected: (_) {},
      onDictionaryLookup: (_) {},
      onClearDictionary: () {},
    ),
    documentViewer: Builder(
      builder: (context) => ColoredBox(
        color: AppPalette.of(context).desk,
        child: const SamplePage(),
      ),
    ),
  ),
);

Widget _tools() => _shell(
  AppNavigationItem.tools,
  ToolsDesktopLayout(openFile: sampleBooks.first.path, onToolTap: (_, _) {}),
);

const _mergeInputs = [
  MergePdfToolInput(
    filePath: 'C:/Users/Ada/Documents/Cover letter.pdf',
    pageCount: 2,
  ),
  MergePdfToolInput(
    filePath: 'C:/Users/Ada/Documents/Portfolio.pdf',
    pageSelection: '1-2, 4-5, 7-24',
    pageCount: 24,
  ),
  MergePdfToolInput(
    filePath: 'C:/Users/Ada/Documents/References.pdf',
    pageSelection: '1-3, 7',
    pageCount: 7,
  ),
];

Widget _merge() => _shell(
  AppNavigationItem.tools,
  PagePreviewScope(
    renderer: FakePagePreviews({
      for (final input in _mergeInputs) input.filePath: input.pageCount!,
    }),
    child: MergePdfView(
      viewModel: const MergePdfViewModel(
        inputs: _mergeInputs,
        outputFileName: 'Application',
        outputDirectory: r'C:\Users\Ada\Documents',
        hasInputFiles: true,
        canMerge: true,
        totalPages: 28,
      ),
      actions: MergePdfActions(
        task: ToolTaskHandle(),
        onBack: () {},
        onAddFiles: () {},
        onRemoveFile: (_) {},
        onReorder: (_, _) {},
        onPageSelectionChanged: (_, _) {},
        onPageToggled: (_, _) {},
        onPagesCounted: (_, _) {},
        onOutputFileNameChanged: (_) {},
        onChooseOutputFolder: () {},
        onMerge: () {},
      ),
    ),
  ),
);

/// The window with rounded corners and a shadow, on a clear background.
Widget _framed(ThemeData theme, Size window, Widget child) => RepaintBoundary(
  key: _boundary,
  child: Padding(
    padding: _margin,
    child: Container(
      // Keeps a dark window's edge visible on GitHub's dark page.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: theme.brightness == Brightness.dark
            ? Border.all(color: const Color(0x33FFFFFF))
            : null,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D0B0D1A),
            blurRadius: 32,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox.fromSize(
          size: window,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: child),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  late Directory temporary;
  late Map<String, File> covers;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
    temporary = Directory.systemTemp.createTempSync('velin_covers_');
    covers = await drawCovers(temporary);
  });

  tearDownAll(() => temporary.deleteSync(recursive: true));

  final screens = <String, Widget Function()>{
    'home': () => _home(covers),
    'reader': _reader,
    'tools': _tools,
    'merge': _merge,
  };

  for (final MapEntry(key: name, value: build) in screens.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('$name ${brightness.name}', (tester) async {
        final window = name == 'tools' ? _toolsWindow : _window;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('window_manager'),
          (_) async => false,
        );
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = _margin.inflateSize(window);
        addTearDown(tester.view.reset);
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        debugDisableShadows = false;

        // A cover still loading in the previous test's zone never finishes.
        imageCache
          ..clear()
          ..clearLiveImages();

        try {
          await tester.pumpWidget(
            _framed(
              brightness == Brightness.light
                  ? AppTheme.light()
                  : AppTheme.dark(),
              window,
              build(),
            ),
          );
          // Covers and previews load outside the test's fake time, a step per
          // round.
          bool loading() => tester
              .widgetList<RawImage>(find.byType(RawImage))
              .any((picture) => picture.image == null);
          for (var i = 0; i < 5 || (loading() && i < 100); i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 40)),
            );
            await tester.pump(const Duration(milliseconds: 200));
          }
          expect(loading(), isFalse, reason: 'a picture never loaded');
          await tester.pump(const Duration(seconds: 1));

          await tester.runAsync(() async {
            final boundary =
                _boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: _pixelRatio);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            image.dispose();
            await File('assets/screenshots/${name}_${brightness.name}.png')
                .writeAsBytes(png!.buffer.asUint8List());
          });
        } finally {
          debugDefaultTargetPlatformOverride = null;
          debugDisableShadows = true;
        }
      });
    }
  }
}
