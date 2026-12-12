import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/core/page_selection/page_selection.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/domain/domain.dart';

@immutable
class MergePdfToolInput extends Equatable {
  const MergePdfToolInput({required this.filePath, this.pageSelection});

  final String filePath;
  final String? pageSelection;

  MergePdfToolInput copyWith({String? pageSelection}) {
    return MergePdfToolInput(
      filePath: filePath,
      pageSelection: pageSelection ?? this.pageSelection,
    );
  }

  @override
  List<Object?> get props => [filePath, pageSelection];
}

extension MergePdfMapper on MergePdfToolInput {
  MergePdfInput toPdfInput() {
    final selectionText = pageSelection?.trim();

    if (selectionText == null || selectionText.isEmpty) {
      return MergePdfInput(file: File(filePath));
    }

    return MergePdfInput(
      file: File(filePath),
      selection: const PageSelectionParser().parse(selectionText),
    );
  }
}
