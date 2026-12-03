import 'dart:math' as math;

import 'package:prifono_caa/features/boards/domain/board_card.dart';

/// Retângulo em pontos do PDF, com origem no canto superior esquerdo da grade.
typedef SheetRect = ({double left, double top, double width, double height});

/// A orientação do papel segue a grade (ADR-051): mais colunas que linhas =
/// paisagem; grade quadrada ou alta = retrato.
bool sheetIsLandscape({required int columns, required int rows}) {
  return columns > rows;
}

/// Onde o card cai dentro de uma área de [width] × [height].
SheetRect sheetCellRect(
  CardPlacement placement, {
  required double width,
  required double height,
  required int columns,
  required int rows,
  required double gap,
}) {
  final cellWidth = (width - gap * (columns - 1)) / columns;
  final cellHeight = (height - gap * (rows - 1)) / rows;
  return (
    left: placement.col * (cellWidth + gap),
    top: placement.row * (cellHeight + gap),
    width: placement.colSpan * cellWidth + (placement.colSpan - 1) * gap,
    height: placement.rowSpan * cellHeight + (placement.rowSpan - 1) * gap,
  );
}

/// Posições 1 × 1 que nenhum card cobre, em ordem de leitura.
List<CardPlacement> sheetBlankCells({
  required int columns,
  required int rows,
  required Iterable<CardPlacement> placements,
}) {
  final used = placements.toList();
  return [
    for (var row = 0; row < rows; row++)
      for (var col = 0; col < columns; col++)
        if (!used.any(CardPlacement(col: col, row: row).overlaps))
          CardPlacement(col: col, row: row),
  ];
}

/// Tamanho da fonte do rótulo: cresce com o card e encolhe quando a palavra
/// mais longa não cabe na largura ou o texto passa de duas linhas.
double sheetLabelSize(
  String label, {
  required double width,
  required double height,
}) {
  const minSize = 6.0;
  const maxSize = 24.0;
  // Largura média de um caractere em negrito, em proporção do tamanho.
  const charWidth = 0.62;

  var size = (math.min(width, height) * 0.14).clamp(minSize, maxSize);
  if (label.isEmpty) {
    return size;
  }
  final longest = label
      .split(' ')
      .fold<int>(0, (longer, word) => math.max(longer, word.length));
  size = math.min(size, width / (longest * charWidth));
  size = math.min(size, 1.8 * width / (label.length * charWidth));
  return math.max(minSize, size);
}
