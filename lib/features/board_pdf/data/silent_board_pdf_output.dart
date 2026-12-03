import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:prifono_caa/features/board_pdf/domain/board_pdf_output.dart';

/// Saída que não faz nada. É o padrão do `AppScope`, para os testes não
/// dependerem do sistema; o `main.dart` entrega a saída real (ADR-053).
class SilentBoardPdfOutput implements BoardPdfOutput {
  const SilentBoardPdfOutput();

  @override
  Future<bool> printPdf({
    required Uint8List bytes,
    required String name,
    required bool landscape,
  }) {
    return Future<bool>.value(false);
  }

  @override
  Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
    Rect? origin,
  }) {
    return Future<bool>.value(false);
  }
}
