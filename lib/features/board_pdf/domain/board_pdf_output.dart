import 'dart:typed_data';
import 'dart:ui' show Rect;

/// Para onde o PDF vai. A interface existe para os testes de tela não
/// dependerem do sistema de impressão.
abstract interface class BoardPdfOutput {
  /// Abre o diálogo de impressão do sistema. `false` = não imprimiu.
  Future<bool> printPdf({
    required Uint8List bytes,
    required String name,
    required bool landscape,
  });

  /// Abre o compartilhamento do sistema. [origin] posiciona o balão no iPad.
  Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
    Rect? origin,
  });
}
