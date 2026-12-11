import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';

/// Linhas do rodapé de licença (ADR-023 e ADR-068): a atribuição do ARASAAC
/// no idioma do app, UMA vez só, e o aviso de uso não comercial e mesma
/// licença.
List<String> arasaacFooterLines({
  required String attribution,
  required String terms,
}) {
  final lines = <String>[];
  for (final line in [attribution, terms]) {
    final clean = printableText(line);
    if (clean.isNotEmpty) lines.add(clean);
  }
  return lines;
}
