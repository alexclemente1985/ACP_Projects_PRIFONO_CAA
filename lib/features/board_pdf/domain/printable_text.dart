/// Texto que a fonte do PDF (Liberation Sans) consegue desenhar.
///
/// Lista fechada de propósito: latim básico e estendido (pt, es, en) mais a
/// pontuação que o teclado do celular insere sozinho. O resto (emoji, por
/// exemplo) sai do texto, para nunca virar erro ou quadrado no papel.
library;

const Set<int> _extraRunes = {
  0x2013, 0x2014, // travessões
  0x2018, 0x2019, 0x201A, // aspas simples curvas
  0x201C, 0x201D, 0x201E, // aspas duplas curvas
  0x2022, 0x2026, // marcador e reticências
  0x20AC, 0x2122, // euro e marca registrada
};

bool _isPrintable(int rune) {
  return (rune >= 0x20 && rune <= 0x7E) ||
      (rune >= 0xA0 && rune <= 0x17F) ||
      _extraRunes.contains(rune);
}

/// Junta quebras de linha e espaços repetidos e remove o que não é imprimível.
String printableText(String text) {
  final spaced = text.replaceAll(RegExp(r'\s+'), ' ');
  final kept = String.fromCharCodes(spaced.runes.where(_isPrintable));
  return kept.replaceAll(RegExp(' {2,}'), ' ').trim();
}

/// Nome do arquivo ao compartilhar: só letras, números, espaço, `.`, `_`, `-`.
String pdfFileName(String boardName) {
  final clean = printableText(boardName)
      .replaceAll(RegExp(r'[^A-Za-zÀ-ÖØ-öø-ÿ0-9 ._-]'), '')
      .replaceAll(RegExp(' {2,}'), ' ')
      .replaceAll(RegExp(r'^[ .]+|[ .]+$'), '');
  final limited = clean.length > 60 ? clean.substring(0, 60).trim() : clean;
  return '${limited.isEmpty ? 'prancha' : limited}.pdf';
}
