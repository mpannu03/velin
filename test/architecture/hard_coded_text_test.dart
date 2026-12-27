import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:flutter_test/flutter_test.dart';

import 'source_scanner.dart';

/// Widgets whose first positional argument is text shown to the user.
const _textWidgets = {'Text', 'SelectableText'};

/// Named arguments that are text shown to (or read out for) the user.
const _textArguments = {
  'errorText',
  'helperText',
  'hintText',
  'labelText',
  'message',
  'semanticLabel',
  'semanticsLabel',
  'tooltip',
};

// Existing debt. May only shrink.
const _allowList = <String>{};

/// User-facing text comes from lib/l10n/app_en.arb, never from a literal.
void main() {
  test('user-facing text is localized, not hard-coded', () {
    final found = <String>[];

    for (final file in scanLib()) {
      if (!_isUi(file.path)) continue;
      final visitor = _HardCodedTextVisitor();
      file.unit.accept(visitor);
      found.addAll(visitor.literals.map((text) => '${file.path}: $text'));
    }

    expectNoNewViolations(
      found: found,
      allowed: _allowList,
      rule: 'hard-coded user-facing text',
    );
  });
}

bool _isUi(String path) =>
    path.startsWith('lib/features/') ||
    path.startsWith('lib/shared/') ||
    path.startsWith('lib/app/');

class _HardCodedTextVisitor extends RecursiveAstVisitor<void> {
  final literals = <String>[];

  // `Text('x')` parses as a method call when it is not `const` or `new`.
  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null && _textWidgets.contains(node.methodName.name)) {
      _checkFirstPositional(node.argumentList);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.constructorName.type.name.lexeme;
    if (node.constructorName.name == null && _textWidgets.contains(type)) {
      _checkFirstPositional(node.argumentList);
    }
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    if (_textArguments.contains(node.name.lexeme)) {
      _check(node.argumentExpression);
    }
    super.visitNamedArgument(node);
  }

  void _checkFirstPositional(ArgumentList arguments) {
    final positional = arguments.arguments.whereType<Expression>();
    if (positional.isNotEmpty) _check(positional.first);
  }

  void _check(Expression expression) {
    switch (expression) {
      case StringLiteral() when _hasWords(expression):
        literals.add(expression.toSource());
      // `name ?? 'Untitled'` and `isOpen ? 'Close' : 'Open'`.
      case BinaryExpression(:final leftOperand, :final rightOperand)
          when expression.operator.lexeme == '??':
        _check(leftOperand);
        _check(rightOperand);
      case ConditionalExpression(:final thenExpression, :final elseExpression):
        _check(thenExpression);
        _check(elseExpression);
      default:
    }
  }

  /// Whether the literal's own text (not interpolated values) has letters.
  static bool _hasWords(StringLiteral literal) {
    final parts = switch (literal) {
      SimpleStringLiteral(:final value) => [value],
      StringInterpolation(:final elements) => [
        for (final element in elements)
          if (element is InterpolationString) element.value,
      ],
      AdjacentStrings(:final strings) => [
        for (final string in strings)
          if (_hasWords(string)) 'x',
      ],
    };
    return parts.any(_letter.hasMatch);
  }

  static final _letter = RegExp('[A-Za-z]');
}
