import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/copy_with/copy_with.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/domain/domain.dart';

/// A file to merge and which of its pages to keep.
@immutable
class MergePdfToolInput extends Equatable {
  const MergePdfToolInput({
    required this.filePath,
    this.pageSelection,
    this.pageCount,
  });

  final String filePath;

  /// The kept pages as text, e.g. `1-3, 7`. `null` keeps every page; empty
  /// keeps none once [pageCount] is known.
  final String? pageSelection;

  /// Pages in the file, or `null` until it has been opened.
  final int? pageCount;

  /// The kept pages in order, or `null` while [pageCount] is not known or
  /// when [pageSelection] does not fit the file.
  List<int>? get pages {
    final total = pageCount;
    if (total == null) return null;

    final text = pageSelection?.trim();
    if (text == null) return _allPages(total);
    if (text.isEmpty) return const [];

    try {
      return const PageSelectionParser().parse(text).resolve(total);
    } on PageSelectionError {
      return null;
    }
  }

  /// The known page count does not fit what the user typed.
  bool get hasInvalidSelection => pageCount != null && pages == null;

  /// No page of the file is kept.
  bool get isLeftOut => pages?.isEmpty ?? false;

  /// What the pages field shows: every page is spelled out once the count is
  /// known.
  String get selectionText {
    final total = pageCount;
    return pageSelection ??
        (total == null ? '' : formatPageSelection(_allPages(total)));
  }

  MergePdfToolInput withSelectionText(String value) {
    // Without a page count an empty field can only mean "every page".
    final keepsAll = pageCount == null && value.trim().isEmpty;
    return copyWith(pageSelection: keepsAll ? null : value);
  }

  /// Leaves [page] out, or takes it back in at its place.
  MergePdfToolInput togglePage(int page) {
    final total = pageCount;
    if (total == null) return this;

    final kept = pages ?? _allPages(total);
    final List<int> updated;
    if (kept.contains(page)) {
      updated = [
        for (final other in kept)
          if (other != page) other,
      ];
    } else {
      final next = kept.indexWhere((other) => other > page);
      updated = [...kept]..insert(next < 0 ? kept.length : next, page);
    }

    return copyWith(pageSelection: formatPageSelection(updated));
  }

  static List<int> _allPages(int total) => [
    for (var page = 1; page <= total; page++) page,
  ];

  MergePdfToolInput copyWith({Object? pageSelection = unset, int? pageCount}) {
    return MergePdfToolInput(
      filePath: filePath,
      pageSelection: copyNullable(pageSelection, this.pageSelection),
      pageCount: pageCount ?? this.pageCount,
    );
  }

  @override
  List<Object?> get props => [filePath, pageSelection, pageCount];
}

extension MergePdfMapper on MergePdfToolInput {
  /// What the engine merges. Throws a [PageSelectionError] when the pages do
  /// not fit the file.
  MergePdfInput toPdfInput() {
    final selectionText = pageSelection?.trim();

    if (selectionText == null || selectionText.isEmpty) {
      return MergePdfInput(file: File(filePath));
    }

    final selection = const PageSelectionParser().parse(selectionText);
    if (pageCount case final total?) selection.resolve(total);

    return MergePdfInput(file: File(filePath), selection: selection);
  }
}
