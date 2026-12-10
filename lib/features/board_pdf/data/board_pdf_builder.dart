import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:prifono_caa/features/board_pdf/domain/board_sheet.dart';
import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';
import 'package:prifono_caa/features/board_pdf/domain/sheet_footer.dart';
import 'package:prifono_caa/features/board_pdf/domain/sheet_geometry.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';

/// Fontes embutidas no PDF (Liberation Sans, licença OFL, ADR-051).
class BoardPdfFonts {
  const BoardPdfFonts({required this.regular, required this.bold});

  static const String regularAsset = 'assets/fonts/LiberationSans-Regular.ttf';
  static const String boldAsset = 'assets/fonts/LiberationSans-Bold.ttf';

  final ByteData regular;
  final ByteData bold;

  static Future<BoardPdfFonts> load(AssetBundle bundle) async {
    return BoardPdfFonts(
      regular: await bundle.load(regularAsset),
      bold: await bundle.load(boldAsset),
    );
  }
}

/// Desenha uma prancha em uma página A4: nome, grade e, se houver, rodapé.
class BoardPdfBuilder {
  const BoardPdfBuilder({required this.fonts});

  final BoardPdfFonts fonts;

  static const double _margin = 10 * PdfPageFormat.mm;
  static const double _titleHeight = 26;
  static const double _spacing = 6;
  static const double _gap = 6;
  static const double _cardPadding = 4;
  static const PdfColor _ink = PdfColor.fromInt(0xFF1B1B1F);
  static const PdfColor _blankOutline = PdfColor.fromInt(0xFF757575);
  static const double _blankOutlineWidth = 1;

  /// Folga em volta da grade: o contorno é desenhado metade para fora da
  /// caixa, e a grade corta o que passa da borda.
  static const double _gridInset = 1;

  static PdfPageFormat pageFormatFor(BoardSheet sheet) {
    return sheetIsLandscape(columns: sheet.columns, rows: sheet.rows)
        ? PdfPageFormat.a4.landscape
        : PdfPageFormat.a4.portrait;
  }

  Future<Uint8List> build(
    BoardSheet sheet, {
    required List<String> footerLines,
  }) {
    final title = printableText(sheet.name);
    final document = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(fonts.regular),
        bold: pw.Font.ttf(fonts.bold),
      ),
      title: title,
      creator: 'Privox',
    );
    final format = pageFormatFor(sheet);
    final width = format.width - 2 * _margin;
    final footerHeight = sheetFooterHeight(footerLines.length);
    final footerSpace = footerLines.isEmpty ? 0.0 : footerHeight + _spacing;
    // O 1 ponto de sobra evita estouro por arredondamento.
    final gridHeight = format.height -
        2 * _margin -
        _titleHeight -
        _spacing -
        footerSpace -
        1;

    document.addPage(
      pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(_margin),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: width,
              height: _titleHeight,
              child: pw.Text(
                title,
                maxLines: 1,
                style: const pw.TextStyle(
                  color: _ink,
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: _spacing),
            pw.SizedBox(
              width: width,
              height: gridHeight,
              child: _grid(sheet, width, gridHeight),
            ),
            if (footerLines.isNotEmpty) ...[
              pw.SizedBox(height: _spacing),
              pw.SizedBox(
                width: width,
                height: footerHeight,
                child: _footer(footerLines),
              ),
            ],
          ],
        ),
      ),
    );
    return document.save();
  }

  pw.Widget _grid(BoardSheet sheet, double width, double height) {
    SheetRect rectOf(CardPlacement placement) {
      final rect = sheetCellRect(
        placement,
        width: width - 2 * _gridInset,
        height: height - 2 * _gridInset,
        columns: sheet.columns,
        rows: sheet.rows,
        gap: _gap,
      );
      return (
        left: rect.left + _gridInset,
        top: rect.top + _gridInset,
        width: rect.width,
        height: rect.height,
      );
    }

    final blanks = sheetBlankCells(
      columns: sheet.columns,
      rows: sheet.rows,
      placements: sheet.cells.map((cell) => cell.placement),
    );
    return pw.Stack(
      children: [
        for (final blank in blanks) _positioned(rectOf(blank), _blank()),
        for (final cell in sheet.cells)
          _positioned(
            rectOf(cell.placement),
            _card(cell, rectOf(cell.placement)),
          ),
      ],
    );
  }

  pw.Widget _positioned(SheetRect rect, pw.Widget child) {
    return pw.Positioned(
      left: rect.left,
      top: rect.top,
      child: pw.SizedBox(width: rect.width, height: rect.height, child: child),
    );
  }

  pw.Widget _blank() {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(
          color: _blankOutline,
          width: _blankOutlineWidth,
        ),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
    );
  }

  pw.Widget _card(SheetCell cell, SheetRect rect) {
    final label = printableText(cell.label);
    final image = _decode(cell.image);
    final innerWidth = math.max<double>(1, rect.width - 2 * _cardPadding);
    final text = label.isEmpty
        ? null
        : pw.Text(
            label,
            textAlign: pw.TextAlign.center,
            maxLines: image == null ? 4 : 2,
            style: pw.TextStyle(
              color: PdfColor.fromInt(cell.foregroundArgb),
              fontSize: sheetLabelSize(
                label,
                width: innerWidth,
                height: rect.height,
              ),
              fontWeight: pw.FontWeight.bold,
            ),
          );

    return pw.Container(
      padding: const pw.EdgeInsets.all(_cardPadding),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(cell.backgroundArgb),
        border: pw.Border.all(color: _ink, width: 1.2),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: image == null
          ? pw.Center(child: text ?? pw.SizedBox())
          : pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Expanded(
                  // Placa branca atrás da imagem, pictograma ou foto, inteira como
                  // na tela (ADR-029, ADR-064).
                  child: pw.Container(
                    color: PdfColors.white,
                    padding: const pw.EdgeInsets.all(2),
                    child: pw.Center(
                      child: pw.Image(image, fit: pw.BoxFit.contain),
                    ),
                  ),
                ),
                if (text != null) ...[pw.SizedBox(height: 2), text],
              ],
            ),
    );
  }

  pw.Widget _footer(List<String> lines) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        for (final line in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Text(
              line,
              style: const pw.TextStyle(color: _ink, fontSize: 7),
            ),
          ),
      ],
    );
  }

  /// Imagem ilegível não derruba a impressão: o card sai só com o texto.
  static pw.ImageProvider? _decode(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) {
      return null;
    }
    try {
      return pw.MemoryImage(bytes);
    } on Object catch (_) {
      return null;
    }
  }
}
