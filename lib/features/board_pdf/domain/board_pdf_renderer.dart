import 'dart:typed_data';

import 'package:prifono_caa/features/board_pdf/domain/board_sheet.dart';

/// Quem desenha o PDF. A interface existe para os testes de tela não
/// precisarem carregar fontes nem gerar o arquivo de verdade (ADR-053).
abstract interface class BoardPdfRenderer {
  Future<Uint8List> render(
    BoardSheet sheet, {
    required List<String> footerLines,
  });
}
