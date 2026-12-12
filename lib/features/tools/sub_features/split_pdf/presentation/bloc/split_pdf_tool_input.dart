import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/sub_features/split_pdf/domain/domain.dart';

/// User-facing model for the Split PDF tool.
@immutable
class SplitPdfToolInput extends Equatable {
  const SplitPdfToolInput({
    required this.filePath,
    this.selections = const [],
    this.pageCount,
  });

  final String filePath;

  /// Page-selection groups; each group becomes its own output PDF.
  final List<String> selections;

  /// Number of pages per output PDF.
  final int? pageCount;

  SplitPdfToolInput copyWith({List<String>? selections, int? pageCount}) {
    return SplitPdfToolInput(
      filePath: filePath,
      selections: selections ?? this.selections,
      pageCount: pageCount ?? this.pageCount,
    );
  }

  @override
  List<Object?> get props => [filePath, selections, pageCount];
}

extension SplitPdfMapper on SplitPdfToolInput {
  SplitPdfInput toSplitInput(SplitPdfMode mode) {
    switch (mode) {
      case SplitPdfMode.bySelection:
        if (selections.isEmpty) {
          throw const EmptyPageSelectionError();
        }

        return SplitPdfInput(
          file: File(filePath),
          mode: mode,
          selections: [
            for (final value in selections)
              const PageSelectionParser().parse(value),
          ],
        );

      case SplitPdfMode.byPageCount:
        final count = pageCount;

        if (count == null || count <= 0) {
          throw ArgumentError('Page count must be greater than zero.');
        }

        return SplitPdfInput(
          file: File(filePath),
          mode: mode,
          pageCount: count,
        );

      case SplitPdfMode.extractAllPages:
        return SplitPdfInput(file: File(filePath), mode: mode);
    }
  }
}
