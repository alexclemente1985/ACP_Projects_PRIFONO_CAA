import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';

/// Linhas do rodapé de licença (ADR-023): o texto oficial em espanhol, a
/// versão no idioma do app e o aviso de uso não comercial e mesma licença.
/// Linhas repetidas (app em espanhol) aparecem uma vez só.
List<String> arasaacFooterLines({
  required String official,
  required String localized,
  required String terms,
}) {
  final lines = <String>[];
  for (final line in [official, localized, terms]) {
    final clean = printableText(line);
    if (clean.isNotEmpty && !lines.contains(clean)) {
      lines.add(clean);
    }
  }
  return lines;
}
