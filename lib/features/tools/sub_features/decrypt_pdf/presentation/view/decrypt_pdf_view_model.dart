import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Decrypt PDF screen shows. Data only; its callbacks are in
/// `DecryptPdfActions`.
class DecryptPdfViewModel extends Equatable {
  const DecryptPdfViewModel({
    required this.inputFilePath,
    required this.outputFileName,
    required this.outputDirectory,
    required this.password,
    required this.isSubmitting,
    required this.canDecrypt,
  });

  factory DecryptPdfViewModel.fromState(DecryptPdfState state) {
    return DecryptPdfViewModel(
      inputFilePath: state.inputFilePath,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      password: state.password,
      isSubmitting: state.isSubmitting,
      canDecrypt: state.canDecrypt,
    );
  }

  final String? inputFilePath;
  final String? outputFileName;
  final String? outputDirectory;
  final String password;
  final bool isSubmitting;
  final bool canDecrypt;

  @override
  List<Object?> get props => [
    inputFilePath,
    outputFileName,
    outputDirectory,
    password,
    isSubmitting,
    canDecrypt,
  ];
}
