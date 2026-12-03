import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/board_pdf/domain/sheet_geometry.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';

void main() {
  SheetRect rectOf(CardPlacement placement) {
    return sheetCellRect(
      placement,
      width: 310,
      height: 210,
      columns: 3,
      rows: 2,
      gap: 5,
    );
  }

  test('paisagem só quando há mais colunas que linhas', () {
    expect(sheetIsLandscape(columns: 6, rows: 4), isTrue);
    expect(sheetIsLandscape(columns: 4, rows: 4), isFalse);
    expect(sheetIsLandscape(columns: 3, rows: 5), isFalse);
  });

  test('posição de um card 1 × 1', () {
    final rect = rectOf(const CardPlacement(col: 1, row: 1));

    expect(rect.left, 105);
    expect(rect.top, 107.5);
    expect(rect.width, 100);
    expect(rect.height, 102.5);
  });

  test('card que ocupa 2 × 2 inclui os vãos', () {
    final rect = rectOf(
      const CardPlacement(col: 0, row: 0, colSpan: 2, rowSpan: 2),
    );

    expect(rect.width, 205);
    expect(rect.height, 210);
  });

  test('posições vazias descontam todo o espaço do card', () {
    final blanks = sheetBlankCells(
      columns: 3,
      rows: 2,
      placements: const [CardPlacement(col: 0, row: 0, colSpan: 2)],
    );

    expect(blanks, const [
      CardPlacement(col: 2, row: 0),
      CardPlacement(col: 0, row: 1),
      CardPlacement(col: 1, row: 1),
      CardPlacement(col: 2, row: 1),
    ]);
  });

  test('o rótulo encolhe com palavra longa e respeita os limites', () {
    final short = sheetLabelSize('Eu', width: 100, height: 100);
    final long = sheetLabelSize(
      'Otorrinolaringologista',
      width: 100,
      height: 100,
    );
    final huge = sheetLabelSize('a' * 300, width: 40, height: 40);

    expect(short, closeTo(14, 0.001));
    expect(long, lessThan(short));
    expect(huge, 6);
    expect(sheetLabelSize('Eu', width: 900, height: 900), 24);
  });
}
