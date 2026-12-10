import 'package:prifono_caa/features/board_pdf/domain/arasaac_footer.dart';
import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';

/// Rodapé da folha conforme o que foi impresso nela (ADR-066).
///
/// - Com pictograma: atribuição e licença do ARASAAC.
/// - Com foto própria: a frase que separa as fotos dos recursos do ARASAAC.
/// - Só texto: nenhum rodapé.
List<String> sheetFooterLines({
  required bool hasPictogram,
  required bool hasPhoto,
  required String official,
  required String localized,
  required String terms,
  required String photos,
}) {
  final photoLine = printableText(photos);
  return [
    if (hasPictogram)
      ...arasaacFooterLines(
        official: official,
        localized: localized,
        terms: terms,
      ),
    if (hasPhoto && photoLine.isNotEmpty) photoLine,
  ];
}

/// Altura reservada no pé da página, em pontos: cada parágrafo ocupa no máximo
/// duas linhas de 7 pt na largura do A4 em retrato. Sem rodapé, a grade fica
/// com o espaço.
double sheetFooterHeight(int paragraphs) => paragraphs * 20.0;
