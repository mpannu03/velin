import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pdfrx_engine/pdfrx_engine.dart';
import 'package:velin/core/error/error.dart';
import 'package:velin/core/file/safe_file_writer.dart';
import 'package:velin/core/page_selection/page_selection_error.dart';
import 'package:velin/core/task/task_context.dart';
import 'package:velin/features/tools/sub_features/split_pdf/domain/domain.dart';

/// [SplitPdfEngine] on pdfium, through pdfrx.
final class PdfSplitPdfEngine implements SplitPdfEngine {
  const PdfSplitPdfEngine();

  @override
  Future<List<File>> split({
    required SplitPdfInput input,
    required Directory outputDirectory,
    TaskContext? context,
    OverwriteConfirmation? confirmOverwrite,
  }) async {
    PdfDocument? sourceDocument;

    try {
      sourceDocument = await PdfDocument.openFile(input.file.path);

      final pageCount = sourceDocument.pages.length;

      if (pageCount == 0) {
        throw StateError('The PDF contains no pages.');
      }

      final pageGroups = _resolvePageGroups(
        input: input,
        totalPages: pageCount,
      );

      if (pageGroups.isEmpty) {
        throw StateError('No pages selected for splitting.');
      }

      await outputDirectory.create(recursive: true);

      final source = sourceDocument;
      final outputFiles = <File>[];

      final planned = [
        for (final (index, pages) in pageGroups.indexed)
          File(
            p.join(outputDirectory.path, _buildFileName(input, pages, index)),
          ),
      ];

      await confirmOverwrites(planned, confirmOverwrite);

      // Cancelling removes the files already written, so the folder is left
      // as it was.
      return await discardOnCancel(outputFiles, () async {
        for (final (index, pages) in pageGroups.indexed) {
          context?.throwIfCancelled();
          context?.reportProgress(index, pageGroups.length);

          outputFiles.add(await _writeGroup(source, pages, planned[index]));
        }

        context?.reportProgress(pageGroups.length, pageGroups.length);

        return outputFiles;
      });
    } finally {
      await sourceDocument?.dispose();
    }
  }

  Future<File> _writeGroup(
    PdfDocument source,
    List<int> pages,
    File outputFile,
  ) async {
    final outputDocument = await PdfDocument.createNew(
      sourceName: outputFile.path,
    );

    try {
      outputDocument.pages = [
        for (final pageNumber in pages) source.pages[pageNumber - 1],
      ];

      return await writeBytesAtomically(
        outputFile,
        await outputDocument.encodePdf(),
      );
    } finally {
      await outputDocument.dispose();
    }
  }

  List<List<int>> _resolvePageGroups({
    required SplitPdfInput input,
    required int totalPages,
  }) {
    switch (input.mode) {
      case SplitPdfMode.bySelection:
        if (input.selections.isEmpty) {
          throw ArgumentError('At least one page selection is required.');
        }

        return [
          for (final selection in input.selections)
            _resolveSelection(selection.resolve(totalPages), totalPages),
        ];

      case SplitPdfMode.byPageCount:
        final count = input.pageCount;

        if (count == null || count <= 0) {
          throw ArgumentError('Page count must be greater than zero.');
        }

        return [
          for (var start = 1; start <= totalPages; start += count)
            [
              for (
                var page = start;
                page < start + count && page <= totalPages;
                page++
              )
                page,
            ],
        ];

      case SplitPdfMode.extractAllPages:
        return [
          for (var page = 1; page <= totalPages; page++) [page],
        ];
    }
  }

  List<int> _resolveSelection(List<int> pages, int totalPages) {
    if (pages.isEmpty) {
      throw ArgumentError('A page selection cannot be empty.');
    }

    for (final page in pages) {
      if (page < 1 || page > totalPages) {
        throw InvalidPageSelectionFailure(
          PageSelectionOutOfBoundsError(page: page, totalPages: totalPages),
        );
      }
    }

    return pages;
  }

  String _buildFileName(SplitPdfInput input, List<int> pages, int index) {
    final fileName = input.file.uri.pathSegments.last;
    final extensionIndex = fileName.lastIndexOf('.');

    final baseName = extensionIndex > 0
        ? fileName.substring(0, extensionIndex)
        : fileName;

    switch (input.mode) {
      case SplitPdfMode.bySelection:
        return '${baseName}_selection_${index + 1}.pdf';

      case SplitPdfMode.byPageCount:
        return '${baseName}_pages_${pages.first}-${pages.last}.pdf';

      case SplitPdfMode.extractAllPages:
        return '${baseName}_page_${pages.first}.pdf';
    }
  }
}
