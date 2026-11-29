import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'source_scanner.dart';

/// Which top-level `lib/` folders each layer may import. `app` and
/// `main.dart` are the composition root and may import anything.
const _allowedLayers = <String, Set<String>>{
  'core': {'core'},
  'shared': {'shared', 'core', 'l10n'},
  'engine': {'engine', 'core'},
  'data': {'data', 'core'},
  'services': {'services', 'core'},
  'features': {'features', 'core', 'shared', 'engine', 'services', 'l10n'},
};

/// Folders a feature (or a tools sub-feature) may contain, next to its
/// public barrel `<name>.dart`.
const _featureFolders = {
  'bloc',
  'layout',
  'models',
  'registry',
  'sub_features',
  'view',
  'widgets',
};

const _maxUiLines = 300;
const _maxLines = 400;

// Existing debt. These lists may only shrink: the test fails when an entry
// is fixed until it is removed here.

const _layerAllowList = {
  'lib/core/recent/recent_document_service.dart -> lib/engine/rendering/rendering.dart',
};

const _dumbWidgetAllowList = {
  'lib/features/document_workspace/widgets/panel/dictionary_panel.dart -> lib/features/document_workspace/bloc/bloc.dart',
  'lib/features/document_workspace/widgets/panel/document_workspace_panel.dart -> lib/features/document_workspace/bloc/bloc.dart',
  'lib/features/tools/sub_features/pdf_to_image/widgets/resolution_editor.dart -> lib/features/tools/sub_features/pdf_to_image/bloc/bloc.dart',
  'lib/features/tools/widgets/tool_action_bar.dart -> lib/features/tools/bloc/tool_task_runner.dart',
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

  test('feature widgets are dumb: no bloc imports', () {
    final found = [
      for (final file in files)
        if (file.layer == 'features' && file.path.contains('/widgets/')) ...[
          for (final target in file.localImports)
            if (target.contains('/bloc/')) '${file.path} -> $target',
          for (final package in file.packageImports)
            if (package.startsWith('package:flutter_bloc/') ||
                package.startsWith('package:bloc/'))
              '${file.path} -> $package',
        ],
    ];

    expectNoNewViolations(
      found: found,
      allowed: _dumbWidgetAllowList,
      rule: 'dumb widgets',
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
      for (final entity in dir.listSync()) {
        final entry = entity.path.replaceAll(r'\', '/');
        final base = entry.split('/').last;
        final ok = entity is Directory
            ? _featureFolders.contains(base)
            : base == '$name.dart';
        if (!ok) found.add(entry);
      }
    }

    expectNoNewViolations(
      found: found,
      allowed: _featureShapeAllowList,
      rule: 'feature folder shape',
    );
  });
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
