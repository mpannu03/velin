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

// Existing debt (#46). May only shrink: fixing an entry fails the test until
// it is removed here.
const _allowList = {
  "lib/features/document_workspace/layout/document_workspace_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/document_workspace/widgets/panel/comment_panel.dart: 'No comments'",
  r"lib/features/document_workspace/widgets/panel/comment_panel.dart: 'Page $pageNumber'",
  r"lib/features/document_workspace/widgets/panel/search_panel.dart: 'Page ${result.pageNumber}'",
  "lib/features/home/layout/home_mobile_layout.dart: 'Home Mobile Layout'",
  "lib/features/reader/layout/reader_mobile_layout.dart: 'No document selected'",
  "lib/features/reader/layout/reader_mobile_layout.dart: 'Open document'",
  r"lib/features/reader/layout/reader_mobile_layout.dart: 'Selected document: ${viewModel.selectedDocument!.path}'",
  "lib/features/reader/widgets/mobile_document_switcher.dart: 'Close document'",
  "lib/features/tools/layout/tools_mobile_layout.dart: 'Mobile Tools Layout'",
  "lib/features/tools/sub_features/add_watermark/presentation/layout/add_watermark_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/compress_pdf/presentation/layout/compress_pdf_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/decrypt_pdf/presentation/layout/decrypt_pdf_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/encrypt_pdf/presentation/layout/encrypt_pdf_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/extract_pdf/presentation/layout/extract_pdf_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/image_to_pdf/presentation/layout/image_to_pdf_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/merge_pdf/presentation/layout/merge_pdf_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/pdf_to_image/presentation/layout/pdf_to_image_mobile_layout.dart: 'Mobile Layout'",
  r"lib/features/tools/sub_features/pdf_to_image/presentation/widgets/resolution_editor.dart: '$dpi DPI'",
  "lib/features/tools/sub_features/rotate_pdf/presentation/layout/rotate_pdf_mobile_layout.dart: 'Mobile Layout'",
  "lib/features/tools/sub_features/split_pdf/presentation/layout/split_pdf_mobile_layout.dart: 'Mobile Layout'",
};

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
    if (expression is StringLiteral && _hasWords(expression)) {
      literals.add(expression.toSource());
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
