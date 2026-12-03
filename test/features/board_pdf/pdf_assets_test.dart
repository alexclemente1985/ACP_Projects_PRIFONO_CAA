import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/board_pdf/data/asset_board_pdf_renderer.dart';
import 'package:prifono_caa/features/board_pdf/data/font_licenses.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('o gerador padrão carrega as fontes do app e gera um PDF', () async {
    const sheet = BoardSheet(name: 'Casa', columns: 2, rows: 1, cells: []);

    final bytes = await const AssetBoardPdfRenderer().render(
      sheet,
      footerLines: const ['Rodapé'],
    );

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('a licença da fonte entra na tela de licenças', () async {
    final entries = await liberationFontLicense(rootBundle).toList();

    expect(entries, hasLength(1));
    expect(entries.single.packages, contains('Liberation Sans'));
    final text = entries.single.paragraphs.map((p) => p.text).join(' ');
    expect(text, contains('SIL OPEN FONT LICENSE'));
  });
}
