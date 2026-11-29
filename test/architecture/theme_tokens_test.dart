import 'package:flutter_test/flutter_test.dart';

import 'source_scanner.dart';

/// Hard-coded styling that belongs in `lib/shared/theme` tokens
/// (`AppSpacing`, `AppRadius`, `AppColors`, the `ThemeData`) instead.
final _hardCoded = <RegExp>[
  RegExp(r'Color\(0x[0-9a-fA-F]+\)'),
  RegExp(r'Colors\.(?!transparent\b)\w+'),
  RegExp(r'EdgeInsets\.\w+\([^)]*(?<![\w.])[1-9][^)]*\)'),
  RegExp(r'SizedBox\((?:width|height): *[1-9][\d.]*'),
  RegExp(r'BorderRadius\.circular\([1-9][\d.]*\)'),
  RegExp(r'fontSize: *\d[\d.]*'),
  RegExp(r'\bTextStyle\('),
];

final _whitespace = RegExp(r'\s+');

/// Intentional literals: values that are not part of the app's look.
const _exceptions = {
  // Windows' own close-button hover colours, matched on purpose.
  'lib/app/shell/widgets/velin_window_controls.dart: Color(0xFFC42B1C)',
  'lib/app/shell/widgets/velin_window_controls.dart: Colors.white',
  // The fallback error screen renders when the theme itself may be broken.
  'lib/core/error/global_error_handlers.dart: Color(0x14808080)',
  'lib/core/error/global_error_handlers.dart: Color(0xFF808080)',
  // Watermark colours are user content, not app styling.
  'lib/features/tools/sub_features/add_watermark/utils.dart: Colors.black',
  'lib/features/tools/sub_features/add_watermark/utils.dart: Colors.white',
};

/// Existing debt. May only shrink: fix the literal with a token, then remove
/// its entry here.
const _allowList = {
  'lib/app/commands/app_command_scope.dart: SizedBox(height: 16',
  'lib/engine/pdf/pdf_document_engine.dart: Colors.grey',
  'lib/engine/pdf/pdf_document_engine.dart: EdgeInsets.all(2)',
  'lib/features/document_workspace/widgets/panel/bookmark_panel.dart: EdgeInsets.only( left: (depth + 1)',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.amber',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.blue',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.blueGrey',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.grey',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.orange',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.purple',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.red',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: Colors.teal',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: EdgeInsets.fromLTRB(16, 16, 16, 8)',
  'lib/features/document_workspace/widgets/panel/comment_panel.dart: EdgeInsets.symmetric(horizontal: 16, vertical: 4)',
  'lib/features/document_workspace/widgets/panel/empty_state_shell.dart: EdgeInsets.all(24.0)',
  'lib/features/document_workspace/widgets/panel/page_indicator.dart: TextStyle(',
  'lib/features/document_workspace/widgets/panel/page_indicator.dart: fontSize: 14',
  'lib/features/home/widgets/recent_table.dart: SizedBox(width: 110',
  'lib/features/home/widgets/recent_table.dart: SizedBox(width: 160',
  'lib/features/reader/widgets/reader_empty_state.dart: SizedBox(height: 20',
  'lib/features/reader/widgets/reader_empty_state.dart: SizedBox(height: 6',
  'lib/features/tools/sub_features/add_watermark/widgets/label_slider.dart: SizedBox(width: 110',
  'lib/features/tools/widgets/file_selection/selected_file_item.dart: SizedBox(height: 3',
  'lib/features/tools/widgets/file_selection/single_file_picker.dart: EdgeInsets.symmetric(horizontal: 24, vertical: 32)',
  'lib/features/tools/widgets/file_selection/single_file_picker.dart: SizedBox(height: 16',
  'lib/features/tools/widgets/file_selection/single_file_picker.dart: SizedBox(height: 20',
  'lib/features/tools/widgets/file_selection/single_file_picker.dart: SizedBox(height: 4',
  'lib/features/tools/widgets/file_selection/single_file_picker.dart: SizedBox(width: 14',
  'lib/features/tools/widgets/file_selection/single_file_picker.dart: SizedBox(width: 16',
  'lib/features/tools/widgets/image_selection/image_file_picker_item.dart: SizedBox(height: 3',
  'lib/shared/effects/app_effect_listener.dart: SizedBox(width: 12',
  'lib/shared/effects/app_effect_listener.dart: TextStyle(',
};

void main() {
  test('styling uses theme tokens, not hard-coded values', () {
    final found = <String>{};
    for (final file in scanLib()) {
      if (file.path.startsWith('lib/shared/theme/')) continue;
      final code = file.source
          .split('\n')
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      for (final pattern in _hardCoded) {
        for (final match in pattern.allMatches(code)) {
          final literal = match.group(0)!.replaceAll(_whitespace, ' ');
          found.add('${file.path}: $literal');
        }
      }
    }

    expectNoNewViolations(
      found: found,
      allowed: {..._exceptions, ..._allowList},
      rule: 'theme tokens',
    );
  });
}
