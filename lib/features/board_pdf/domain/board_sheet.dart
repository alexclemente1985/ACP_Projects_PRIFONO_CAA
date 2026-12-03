import 'dart:typed_data';

import 'package:flutter/foundation.dart' show immutable;
import 'package:prifono_caa/features/boards/domain/board_card.dart';

/// Um card como vai para o papel: posição, texto, cores e imagem já lida.
///
/// Não conhece banco, tema nem cache de pictogramas: quem monta é a camada
/// que chama o gerador de PDF.
@immutable
class SheetCell {
  const SheetCell({
    required this.placement,
    required this.label,
    required this.backgroundArgb,
    required this.foregroundArgb,
    this.image,
  });

  final CardPlacement placement;
  final String label;
  final int backgroundArgb;
  final int foregroundArgb;

  /// Bytes da imagem (PNG). `null` = card só com texto.
  final Uint8List? image;
}

/// A prancha que vai ser impressa: uma página.
@immutable
class BoardSheet {
  const BoardSheet({
    required this.name,
    required this.columns,
    required this.rows,
    required this.cells,
  });

  final String name;
  final int columns;
  final int rows;
  final List<SheetCell> cells;
}
