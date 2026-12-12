import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/domain/domain.dart';

/// User-facing model for the Unlock PDF tool.
@immutable
class DecryptPdfToolInput extends Equatable {
  const DecryptPdfToolInput({
    required this.filePath,
    required this.outputFilePath,
    this.password = '',
  });

  final String filePath;
  final String outputFilePath;

  /// The current user or owner password. Empty when the document is
  /// unencrypted, or protected by permissions only.
  final String password;

  DecryptPdfToolInput copyWith({String? password}) {
    return DecryptPdfToolInput(
      filePath: filePath,
      outputFilePath: outputFilePath,
      password: password ?? this.password,
    );
  }

  @override
  List<Object?> get props => [filePath, outputFilePath, password];
}

extension DecryptPdfMapper on DecryptPdfToolInput {
  DecryptPdfInput toDecryptPdfInput() {
    return DecryptPdfInput(
      inputFile: File(filePath),
      outputFile: File(outputFilePath),
      password: password,
    );
  }
}
