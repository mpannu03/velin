import 'dart:io';

import 'package:velin/core/page_selection/page_selection.dart';

/// One file to merge, optionally limited to some of its pages.
class MergePdfInput {
  const MergePdfInput({required this.file, this.selection});

  final File file;
  final PageSelection? selection;
}
