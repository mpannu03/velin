import 'package:pdf_manipulator/pdf_manipulator.dart';
import 'package:velin/core/di/injection.dart';
import 'package:velin/core/document/engine/engine.dart';
import 'package:velin/core/rendering/page_preview_renderer.dart';
import 'package:velin/engine/engine.dart';
import 'package:velin/features/tools/sub_features/add_watermark/data/pdf_add_watermark_engine.dart';
import 'package:velin/features/tools/sub_features/compress_pdf/data/pdf_compress_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/decrypt_pdf/data/pdf_decrypt_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/encrypt_pdf/data/pdf_encrypt_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/extract_pdf/data/pdf_extract_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/image_to_pdf/data/pdf_image_to_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/merge_pdf/data/pdf_merge_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/pdf_to_image/data/pdf_pdf_to_image_engine.dart';
import 'package:velin/features/tools/sub_features/rotate_pdf/data/pdf_rotate_pdf_engine.dart';
import 'package:velin/features/tools/sub_features/split_pdf/data/pdf_split_pdf_engine.dart';
import 'package:velin/features/tools/tools.dart';

void registerEngineDependencies() {
  getIt.registerLazySingleton<DocumentEngineFactory>(
    DocumentEngineFactoryImpl.new,
  );

  getIt.registerLazySingleton<MergePdfEngine>(PdfMergePdfEngine.new);

  getIt.registerLazySingleton<SplitPdfEngine>(PdfSplitPdfEngine.new);

  getIt.registerLazySingleton<ExtractPdfEngine>(PdfExtractPdfEngine.new);

  getIt.registerLazySingleton<RotatePdfEngine>(PdfRotatePdfEngine.new);

  getIt.registerLazySingleton<PdfToImageEngine>(PdfPdfToImageEngine.new);

  getIt.registerLazySingleton<ImageToPdfEngine>(PdfImageToPdfEngine.new);

  getIt.registerLazySingleton<EncryptPdfEngine>(
    () => PdfEncryptPdfEngine(pdf: getIt<Pdf>()),
  );

  getIt.registerLazySingleton<DecryptPdfEngine>(
    () => PdfDecryptPdfEngine(pdf: getIt<Pdf>()),
  );

  getIt.registerLazySingleton<CompressPdfEngine>(PdfCompressPdfEngine.new);

  getIt.registerLazySingleton<AddWatermarkEngine>(
    () => PdfAddWatermarkEngine(pdf: getIt<Pdf>()),
  );

  getIt.registerLazySingleton<PdfPageRenderer>(PdfPageRenderer.new);

  getIt.registerLazySingleton<PagePreviewRenderer>(getIt.call<PdfPageRenderer>);
}
