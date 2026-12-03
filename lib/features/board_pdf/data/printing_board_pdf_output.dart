import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:pdf/pdf.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_pdf_output.dart';
import 'package:printing/printing.dart';

/// Impressão e compartilhamento pelo pacote `printing` (ADR-051).
class PrintingBoardPdfOutput implements BoardPdfOutput {
  const PrintingBoardPdfOutput();

  @override
  Future<bool> printPdf({
    required Uint8List bytes,
    required String name,
    required bool landscape,
  }) {
    return Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: name,
      format: landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
      // O PDF já vem pronto: o sistema ajusta ao papel, sem regerar.
      dynamicLayout: false,
    );
  }

  @override
  Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
    Rect? origin,
  }) {
    return Printing.sharePdf(bytes: bytes, filename: fileName, bounds: origin);
  }
}
