import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'source_scanner.dart';

/// Which top-level `lib/` folders each layer may import
/// (docs/decisions/0001-layer-architecture.md). `app` and `main.dart` are
/// the composition root and may import anything.
const _allowedLayers = <String, Set<String>>{
  'core': {'core'},
  'shared': {'shared', 'core', 'l10n'},
  'engine': {'engine', 'core'},
  'data': {'data', 'core'},
  'platform': {'platform', 'core'},
  'services': {'services', 'core'},
  'features': {'features', 'core', 'shared', 'services', 'l10n'},
};

/// Where the get_it locator may be used: the composition root, the locator
/// itself, and pages (`*_page.dart`), which wire a screen together.
bool _mayUseGetIt(String path) =>
    path == 'lib/main.dart' ||
    path.startsWith('lib/app/') ||
    path.startsWith('lib/core/di/') ||
    (path.startsWith('lib/features/') && path.endsWith('_page.dart'));

/// Dumb UI: gets data and callbacks through its constructor or ViewModel.
bool _isDumbUi(String path) =>
    path.startsWith('lib/features/') &&
    (path.contains('/widgets/') ||
        path.contains('/layout/') ||
        path.endsWith('_view.dart'));

/// Folders a feature (or a tools sub-feature) may contain, next to its
/// public barrel `<name>.dart`.
const _featureFolders = {
  'bloc',
  'data',
  'domain',
  'layout',
  'models',
  'presentation',
  'registry',
  'sub_features',
  'view',
  'widgets',
};

/// UI folders. A feature with `domain/` or `data/` keeps them under
/// `presentation/`, and only there (ADR 0001, rule 6).
const _presentationFolders = {'bloc', 'layout', 'view', 'widgets'};

const _maxUiLines = 300;
const _maxLines = 400;

// Existing debt. These lists may only shrink: the test fails when an entry
// is fixed until it is removed here.

const _layerAllowList = {
  // Features reach engine through core contracts once each tool owns its
  // engine (#43) and the preview widget gets its renderer injected (#45).
  'lib/features/document_workspace/view/document_workspace_page.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/add_watermark/bloc/add_watermark_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/add_watermark/bloc/add_watermark_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/add_watermark/bloc/add_watermark_state.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/add_watermark/view/add_watermark_viewmodel.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/add_watermark/widgets/style_editor.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/add_watermark/widgets/watermark_content_editor.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/compress_pdf/bloc/compress_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/compress_pdf/bloc/compress_pdf_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/decrypt_pdf/bloc/decrypt_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/decrypt_pdf/bloc/decrypt_pdf_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/encrypt_pdf/bloc/encrypt_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/encrypt_pdf/bloc/encrypt_pdf_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/extract_pdf/bloc/extract_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/image_to_pdf/bloc/image_to_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/image_to_pdf/bloc/image_to_pdf_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/image_to_pdf/bloc/image_to_pdf_state.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/image_to_pdf/view/image_to_pdf_viewmodel.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/image_to_pdf/widgets/fit_selector.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/image_to_pdf/widgets/orientation_selector.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/image_to_pdf/widgets/page_size_selector.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/merge_pdf/bloc/merge_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/merge_pdf/bloc/merge_pdf_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/pdf_to_image/bloc/pdf_to_image_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/pdf_to_image/bloc/pdf_to_image_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/pdf_to_image/bloc/pdf_to_image_state.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/pdf_to_image/view/pdf_to_image_viewmodel.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/pdf_to_image/widgets/color_mode_selector.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/pdf_to_image/widgets/format_selector.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/rotate_pdf/bloc/rotate_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/rotate_pdf/bloc/rotate_pdf_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/split_pdf/bloc/split_pdf_cubit.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/split_pdf/bloc/split_pdf_input.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/split_pdf/bloc/split_pdf_state.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/split_pdf/view/split_pdf_viewmodel.dart -> lib/engine/engine.dart',
  'lib/features/tools/sub_features/split_pdf/widgets/split_mode_editor.dart -> lib/engine/engine.dart',
  'lib/features/tools/widgets/file_selection/pdf_pages_preview.dart -> lib/engine/rendering/rendering.dart',
};

const _getItAllowList = <String>{};

const _dumbWidgetAllowList = {
  'lib/features/document_workspace/widgets/panel/dictionary_panel.dart -> lib/features/document_workspace/bloc/bloc.dart',
  'lib/features/document_workspace/widgets/panel/document_workspace_panel.dart -> lib/features/document_workspace/bloc/bloc.dart',
  'lib/features/tools/sub_features/pdf_to_image/widgets/resolution_editor.dart -> lib/features/tools/sub_features/pdf_to_image/bloc/bloc.dart',
  'lib/features/tools/widgets/tool_action_bar.dart -> lib/features/tools/bloc/tool_task_runner.dart',
  'lib/features/tools/widgets/file_selection/pdf_pages_preview.dart -> lib/core/di/injection.dart',
};

const _fileLengthAllowList = {
  'lib/features/document_workspace/bloc/document_workspace_bloc.dart',
  'lib/features/document_workspace/widgets/panel/dictionary_panel.dart',
};

const _featureShapeAllowList = {
  'lib/features/tools/sub_features/add_watermark/utils.dart',
};

void main() {
  final files = scanLib();

  test('layers only import the layers below them', () {
    final found = [
      for (final file in files)
        if (_allowedLayers[file.layer] case final allowed?)
          for (final target in file.localImports)
            if (!allowed.contains(target.split('/')[1]))
              '${file.path} -> $target',
    ];

    expectNoNewViolations(
      found: found,
      allowed: _layerAllowList,
      rule: 'layer imports',
    );
  });

  test('features use other features only through their public barrel', () {
    final found = [
      for (final file in files)
        if (file.layer == 'features')
          for (final target in file.localImports)
            if (_isOtherFeatureInternal(file.path, target))
              '${file.path} -> $target',
    ];

    expectNoNewViolations(
      found: found,
      allowed: const {},
      rule: 'cross-feature imports',
    );
  });

  test('widgets, layouts and views are dumb: no bloc or get_it', () {
    final found = [
      for (final file in files)
        if (_isDumbUi(file.path)) ...[
          for (final target in file.localImports)
            if (target.contains('/bloc/') || target.startsWith('lib/core/di/'))
              '${file.path} -> $target',
          for (final package in file.packageImports)
            if (package.startsWith('package:flutter_bloc/') ||
                package.startsWith('package:bloc/') ||
                package.startsWith('package:get_it/'))
              '${file.path} -> $package',
        ],
    ];

    expectNoNewViolations(
      found: found,
      allowed: _dumbWidgetAllowList,
      rule: 'dumb widgets, layouts and views',
    );
  });

  test('feature layers: domain is pure, presentation skips data', () {
    final found = [
      for (final file in files)
        if (_featureLayer(file.path) case final layer?) ...[
          for (final target in file.localImports)
            if (switch ((layer, _featureLayer(target))) {
              ('domain', 'data' || 'presentation') => true,
              ('presentation', 'data') => true,
              _ => false,
            })
              '${file.path} -> $target',
          if (layer == 'domain')
            for (final package in file.packageImports)
              if (package.startsWith('package:flutter') ||
                  package.startsWith('package:material_ui/'))
                '${file.path} -> $package',
        ],
    ];

    expectNoNewViolations(
      found: found,
      allowed: const {},
      rule: 'feature layers (domain / data / presentation)',
    );
  });

  test('get_it is used only in pages and the composition root', () {
    final found = [
      for (final file in files)
        // Dumb UI is checked, get_it included, by the rule above.
        if (!_mayUseGetIt(file.path) &&
            !_isDumbUi(file.path) &&
            (file.packageImports.any((i) => i.startsWith('package:get_it/')) ||
                file.localImports.contains('lib/core/di/injection.dart')))
          file.path,
    ];

    expectNoNewViolations(
      found: found,
      allowed: _getItAllowList,
      rule: 'get_it outside pages and lib/app/di',
    );
  });

  test('files stay short', () {
    final found = [
      for (final file in files)
        if (file.lineCount > (_isUi(file.path) ? _maxUiLines : _maxLines))
          file.path,
    ];

    expectNoNewViolations(
      found: found,
      allowed: _fileLengthAllowList,
      rule: 'file length ($_maxUiLines UI / $_maxLines other)',
    );
  });

  test('features have a barrel and only the standard folders', () {
    final found = <String>[];
    for (final dir in _featureDirs()) {
      final name = dir.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      final path = dir.path.replaceAll(r'\', '/');
      if (!File('$path/$name.dart').existsSync()) {
        found.add('$path/$name.dart (missing barrel)');
      }
      final folders = {
        for (final entity in dir.listSync().whereType<Directory>())
          entity.path.replaceAll(r'\', '/').split('/').last,
      };
      final layered = folders.contains('domain') || folders.contains('data');
      for (final entity in dir.listSync()) {
        final entry = entity.path.replaceAll(r'\', '/');
        final base = entry.split('/').last;
        final ok = entity is Directory
            ? _featureFolders.contains(base) &&
                  (layered
                      ? !_presentationFolders.contains(base)
                      : base != 'presentation')
            : base == '$name.dart';
        if (!ok) found.add(entry);
      }
      if (layered) found.addAll(_unexpectedPresentationEntries(path));
    }

    expectNoNewViolations(
      found: found,
      allowed: _featureShapeAllowList,
      rule: 'feature folder shape',
    );
  });
}

/// Entries of `<feature>/presentation/` other than the UI folders.
Iterable<String> _unexpectedPresentationEntries(String featurePath) sync* {
  final presentation = Directory('$featurePath/presentation');
  if (!presentation.existsSync()) return;
  for (final entity in presentation.listSync()) {
    final entry = entity.path.replaceAll(r'\', '/');
    if (entity is! Directory ||
        !_presentationFolders.contains(entry.split('/').last)) {
      yield entry;
    }
  }
}

/// Which layer of a layered feature [path] is in: `domain`, `data` or
/// `presentation`, or null outside one. The layer folder sits right below
/// the feature or tools sub-feature folder.
String? _featureLayer(String path) {
  final parts = path.split('/');
  final depth = parts.length > 3 && parts[3] == 'sub_features' ? 5 : 3;
  if (parts.length <= depth + 1) return null;
  final layer = parts[depth];
  return const {'domain', 'data', 'presentation'}.contains(layer)
      ? layer
      : null;
}

/// Whether [target] is inside a different feature than [source] without
/// being that feature's barrel (`lib/features/<name>/<name>.dart`).
bool _isOtherFeatureInternal(String source, String target) {
  final t = target.split('/');
  if (t.length < 3 || t[1] != 'features') return false;
  if (source.split('/')[2] == t[2]) return false;
  return target != 'lib/features/${t[2]}/${t[2]}.dart';
}

bool _isUi(String path) => const [
  '/widgets/',
  '/view/',
  '/layout/',
  '/shell/',
  '/navigation/',
].any(path.contains);

/// Feature folders plus the tools sub-features, which follow the same shape.
Iterable<Directory> _featureDirs() sync* {
  for (final feature in Directory('lib/features').listSync()) {
    if (feature is! Directory) continue;
    yield feature;
    final subFeatures = Directory('${feature.path}/sub_features');
    if (subFeatures.existsSync()) {
      yield* subFeatures.listSync().whereType<Directory>();
    }
  }
}
