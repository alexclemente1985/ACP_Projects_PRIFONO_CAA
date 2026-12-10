import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_pdf/data/board_pdf_builder.dart';
import 'package:prifono_caa/features/board_pdf/domain/arasaac_footer.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_sheet.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';

/// PNG de teste (um anel escuro). Não é pictograma do ARASAAC.
final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAABT0lEQVR42u1bWxKD'
    'IBBjMz2H3v9YepH2AnVKYZ+QfHasJGFBhNgaQRAEsS/Es7HjON491933LUsY0Cs4'
    '0hDJLNzDCKkg3NIIVBOv3ZZUEm5RDagsXoMDKovX4ILq4mc5YQXxM9ywivhRjmib'
    'Ayv1/ghXrCb+X86vCHLXdX39/TzPfK/DWr3/JPoJWmb8Wikisse1/6M+CWr0/owQ'
    'DRN+aUC2nveuBGQW72ECsou3NgErPftHtHApXKVUre7NCqABNIAG0ABNWL7SWtyb'
    'FZDhiLoFnh6hSqlaDS1UGK+W84rpHKBB3HqfENbn8DMCNMSn2BMcEeK1QywR5wJe'
    '2+I9FRxyLhCx/z81BCquCXo5I0NULTI2w6VwlsBiVGgKmVKbEYkxZIuuesflkDG/'
    '68kFWUPMXhykYlRW03xkTnJ7tMW4fOMHE23rT2YIgiCInfEBcBapvzTdhhYAAAAA'
    'SUVORK5CYII=',
);

SheetCell _cell(
  int col,
  int row,
  String label, {
  int colSpan = 1,
  int rowSpan = 1,
  int background = 0xFFFFFFFF,
  Uint8List? image,
}) {
  return SheetCell(
    placement: CardPlacement(
      col: col,
      row: row,
      colSpan: colSpan,
      rowSpan: rowSpan,
    ),
    label: label,
    backgroundArgb: background,
    foregroundArgb: 0xFF1B1B1F,
    image: image,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BoardPdfBuilder builder;
  late List<String> footer;

  setUpAll(() async {
    builder = BoardPdfBuilder(fonts: await BoardPdfFonts.load(rootBundle));
    final l10n = lookupAppLocalizations(const Locale('pt'));
    footer = arasaacFooterLines(
      official: l10n.creditsArasaacOfficial,
      localized: l10n.creditsArasaacBody,
      terms: l10n.creditsArasaacTerms,
    );
  });

  void expectPdf(Uint8List bytes) {
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  }

  test('gera o PDF com cards, vãos e posições vazias', () async {
    final sheet = BoardSheet(
      name: 'Amostra: café da manhã “em casa” 💧',
      columns: 4,
      rows: 3,
      cells: [
        _cell(0, 0, 'Eu', background: 0xFFFFF59D, image: _png),
        _cell(1, 0, 'quero', background: 0xFFC8E6C9, image: _png),
        _cell(2, 0, 'Pão com manteiga', colSpan: 2, rowSpan: 2, image: _png),
        _cell(0, 1, 'Só texto, sem figura'),
        _cell(0, 2, 'Otorrinolaringologista', image: _png),
        _cell(1, 2, '', image: _png),
      ],
    );

    final bytes = await builder.build(sheet, footerLines: footer);

    expectPdf(bytes);
    // Amostra para conferir o desenho a olho (fica fora do git, em build/).
    final file = File('build/amostra_prancha.pdf');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
  });

  test('foto em JPEG, com e sem rodapé, gera PDF', () async {
    final picture = img.Image(width: 500, height: 375);
    img.fill(picture, color: img.ColorRgb8(86, 178, 203));
    img.fillCircle(
      picture,
      x: 250,
      y: 187,
      radius: 120,
      color: img.ColorRgb8(251, 183, 196),
    );
    final photo = img.encodeJpg(picture, quality: 80);
    final sheet = BoardSheet(
      name: 'Família',
      columns: 3,
      rows: 4,
      cells: [
        _cell(0, 0, 'Mamãe', image: photo),
        _cell(1, 0, 'Água', image: _png),
      ],
    );
    final l10n = lookupAppLocalizations(const Locale('pt'));

    final both = await builder.build(
      sheet,
      footerLines: [...footer, l10n.pdfPhotosNotice],
    );

    expectPdf(both);
    expectPdf(await builder.build(sheet, footerLines: const []));
    // Amostra para conferir a olho o rodapé de quatro parágrafos em retrato.
    final file = File('build/amostra_prancha_foto.pdf');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(both);
  });

  test('imagem ilegível não derruba o PDF', () async {
    final sheet = BoardSheet(
      name: 'Casa',
      columns: 2,
      rows: 2,
      cells: [
        _cell(0, 0, 'Água', image: Uint8List.fromList(List.filled(64, 7))),
      ],
    );

    expectPdf(await builder.build(sheet, footerLines: footer));
  });

  test('grade 10 × 10 cheia e grade 1 × 1 geram PDF', () async {
    final full = BoardSheet(
      name: 'Cheia',
      columns: 10,
      rows: 10,
      cells: [
        for (var row = 0; row < 10; row++)
          for (var col = 0; col < 10; col++)
            _cell(col, row, 'Palavra', image: _png),
      ],
    );
    final single = BoardSheet(
      name: 'Uma',
      columns: 1,
      rows: 1,
      cells: [_cell(0, 0, 'Sim')],
    );

    expectPdf(await builder.build(full, footerLines: footer));
    expectPdf(await builder.build(single, footerLines: footer));
  });

  test('a orientação da página segue a grade', () {
    const wide = BoardSheet(name: 'a', columns: 5, rows: 3, cells: []);
    const tall = BoardSheet(name: 'b', columns: 3, rows: 5, cells: []);

    final wideFormat = BoardPdfBuilder.pageFormatFor(wide);
    final tallFormat = BoardPdfBuilder.pageFormatFor(tall);

    expect(wideFormat.width, greaterThan(wideFormat.height));
    expect(tallFormat.width, lessThan(tallFormat.height));
  });
}
