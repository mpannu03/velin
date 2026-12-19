import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';

import 'source_scanner.dart';

/// Callback types: they belong in a page's `XActions`, not its ViewModel.
final _callbackType = RegExp(
  r'^(Function\b|\w*Callback\b|Value(Changed|Setter|Getter)\b)',
);

/// A view takes exactly these, plus `key`.
const _viewArguments = {'viewModel', 'actions'};

/// Extra view arguments, each kept on purpose. May only shrink.
const _allowedExtraArguments = {
  // The engine's page viewer: it keeps its own state (scroll, zoom, the open
  // document) and needs the engine, which a dumb view may not import, so the
  // page builds it once and the view only places it.
  'lib/features/document_workspace/view/document_workspace_view.dart: DocumentWorkspaceView.documentViewer',
};

/// After the ViewModel split (#44) every view gets a data-only ViewModel and
/// an Actions object. These rules keep a new page from sliding back.
void main() {
  final files = scanLib();

  test('ViewModels are Equatable data with no callbacks', () {
    final found = [
      for (final file in files)
        if (file.path.endsWith('_view_model.dart'))
          for (final type in _classes(file))
            if (_name(type).endsWith('ViewModel'))
              ..._viewModelViolations(file.path, type),
    ];

    expectNoNewViolations(
      found: found,
      allowed: const {},
      rule: 'ViewModels extend Equatable and hold no callbacks',
    );
  });

  test('views take only a ViewModel and Actions', () {
    final found = [
      for (final file in files)
        if (file.path.endsWith('_view.dart'))
          for (final type in _classes(file))
            if (_name(type).endsWith('View'))
              ..._viewViolations(file.path, type),
    ];

    expectNoNewViolations(
      found: found,
      allowed: _allowedExtraArguments,
      rule: 'views take only viewModel and actions',
    );
  });
}

Iterable<ClassDeclaration> _classes(SourceFile file) =>
    file.unit.declarations.whereType<ClassDeclaration>();

String _name(ClassDeclaration type) => type.namePart.typeName.lexeme;

Iterable<String> _viewModelViolations(
  String path,
  ClassDeclaration type,
) sync* {
  final name = _name(type);
  if (type.extendsClause?.superclass.name.lexeme != 'Equatable') {
    yield '$path: $name does not extend Equatable';
  }
  for (final field in type.body.members.whereType<FieldDeclaration>()) {
    final fieldType = field.fields.type;
    if (fieldType == null) continue;
    if (fieldType is GenericFunctionType ||
        _callbackType.hasMatch(fieldType.toSource())) {
      for (final variable in field.fields.variables) {
        yield '$path: $name.${variable.name.lexeme} is a callback';
      }
    }
  }
}

Iterable<String> _viewViolations(String path, ClassDeclaration type) sync* {
  final name = _name(type);
  final constructors = type.body.members.whereType<ConstructorDeclaration>();
  for (final constructor in constructors) {
    final arguments = {
      for (final parameter in constructor.parameters.parameters)
        if (parameter.name?.lexeme case final argument? when argument != 'key')
          argument,
    };
    for (final missing in _viewArguments.difference(arguments)) {
      yield '$path: $name lacks $missing';
    }
    for (final extra in arguments.difference(_viewArguments)) {
      yield '$path: $name.$extra';
    }
  }
}
