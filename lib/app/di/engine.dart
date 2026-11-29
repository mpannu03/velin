import 'package:pdf_manipulator/pdf_manipulator.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/engine/engine.dart';

void registerEngineDependencies() {
  getIt.registerLazySingleton<DocumentEngineFactory>(DocumentEngineFactory.new);

  getIt.registerLazySingleton<MergePdfEngine>(MergePdfEngine.new);

  getIt.registerLazySingleton<SplitPdfEngine>(SplitPdfEngine.new);

  getIt.registerLazySingleton<ExtractPdfEngine>(ExtractPdfEngine.new);

  getIt.registerLazySingleton<RotatePdfEngine>(RotatePdfEngine.new);

  getIt.registerLazySingleton<PdfToImageEngine>(PdfToImageEngine.new);

  getIt.registerLazySingleton<ImageToPdfEngine>(ImageToPdfEngine.new);

  getIt.registerLazySingleton<EncryptPdfEngine>(
    () => EncryptPdfEngine(pdf: getIt<Pdf>()),
  );

  getIt.registerLazySingleton<DecryptPdfEngine>(
    () => DecryptPdfEngine(pdf: getIt<Pdf>()),
  );

  getIt.registerLazySingleton<CompressPdfEngine>(CompressPdfEngine.new);

  getIt.registerLazySingleton<AddWatermarkEngine>(
    () => AddWatermarkEngine(pdf: getIt<Pdf>()),
  );

  getIt.registerLazySingleton<PdfPageRenderer>(PdfPageRenderer.new);
}
