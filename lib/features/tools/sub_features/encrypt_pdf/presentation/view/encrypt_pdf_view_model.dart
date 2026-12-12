import 'package:equatable/equatable.dart';
import 'package:velin/features/tools/tools.dart';

/// What the Encrypt PDF screen shows. Data only; its callbacks are in
/// `EncryptPdfActions`.
class EncryptPdfViewModel extends Equatable {
  const EncryptPdfViewModel({
    required this.inputFilePath,
    required this.outputFileName,
    required this.outputDirectory,
    required this.userPassword,
    required this.ownerPassword,
    required this.level,
    required this.permissions,
    required this.isSubmitting,
    required this.canProtect,
  });

  factory EncryptPdfViewModel.fromState(EncryptPdfState state) {
    return EncryptPdfViewModel(
      inputFilePath: state.inputFilePath,
      outputFileName: state.outputFileName,
      outputDirectory: state.outputDirectory,
      userPassword: state.userPassword,
      ownerPassword: state.ownerPassword,
      level: state.level,
      permissions: state.permissions,
      isSubmitting: state.isSubmitting,
      canProtect: state.canProtect,
    );
  }

  final String? inputFilePath;
  final String? outputFileName;
  final String? outputDirectory;
  final String userPassword;
  final String ownerPassword;
  final EncryptPdfEncryptionLevel level;
  final EncryptPdfPermissionPreset permissions;
  final bool isSubmitting;
  final bool canProtect;

  @override
  List<Object?> get props => [
    inputFilePath,
    outputFileName,
    outputDirectory,
    userPassword,
    ownerPassword,
    level,
    permissions,
    isSubmitting,
    canProtect,
  ];
}
