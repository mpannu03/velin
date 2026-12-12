import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Split PDF screen shows. Data only; its callbacks are in
/// `SplitPdfActions`.
class SplitPdfViewModel extends Equatable {
  const SplitPdfViewModel({
    required this.inputFilePath,
    required this.mode,
    required this.selections,
    required this.pageCount,
    required this.outputDirectory,
    required this.isSubmitting,
    required this.canSplit,
  });

  factory SplitPdfViewModel.fromState(SplitPdfState state) {
    return SplitPdfViewModel(
      inputFilePath: state.inputFilePath,
      mode: state.mode,
      selections: state.selections,
      pageCount: state.pageCount,
      outputDirectory: state.outputDirectory,
      isSubmitting: state.isSubmitting,
      canSplit: state.canSplit,
    );
  }

  final String? inputFilePath;
  final SplitPdfMode mode;
  final List<String> selections;
  final String pageCount;
  final String? outputDirectory;
  final bool isSubmitting;
  final bool canSplit;

  @override
  List<Object?> get props => [
    inputFilePath,
    mode,
    selections,
    pageCount,
    outputDirectory,
    isSubmitting,
    canSplit,
  ];
}
