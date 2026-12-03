import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';

void main() {
  test('mantém acentos, aspas curvas e reticências', () {
    const text = 'Não “quero” açaí… ¿Qué tal?';

    expect(printableText(text), text);
  });

  test('remove emoji e junta quebras de linha', () {
    expect(printableText('  Quero\n\tágua 💧 '), 'Quero água');
  });

  test('nome de arquivo sem caracteres problemáticos', () {
    expect(pdfFileName('Casa / escola: manhã'), 'Casa escola manhã.pdf');
  });

  test('nome que não sobra nada vira "prancha"', () {
    expect(pdfFileName('💧 ..'), 'prancha.pdf');
  });
}
