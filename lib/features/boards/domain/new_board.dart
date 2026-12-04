import 'package:flutter/foundation.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/board_layout.dart';

/// Prancha que ainda não tem id: é o que vem de um arquivo e vai para o banco
/// de uma vez só (ADR-054).
@immutable
class NewBoard {
  const NewBoard({
    required this.name,
    required this.gridColumns,
    required this.gridRows,
    this.cards = const [],
  });

  final String name;
  final int gridColumns;
  final int gridRows;
  final List<NewCard> cards;

  NewBoard renamed(String newName) {
    return NewBoard(
      name: newName,
      gridColumns: gridColumns,
      gridRows: gridRows,
      cards: cards,
    );
  }
}

/// Card de uma [NewBoard].
@immutable
class NewCard {
  const NewCard({required this.content, required this.placement, this.linkTo});

  /// O `linkBoardId` daqui é ignorado: o link é o [linkTo].
  final CardContent content;
  final CardPlacement placement;

  /// Posição, na MESMA lista de pranchas, da prancha que o card abre.
  final int? linkTo;

  /// O conteúdo com o link apontando para o id real; [boardIds] segue a ordem
  /// da lista de pranchas.
  CardContent contentFor(List<int> boardIds) {
    final target = linkTo;
    return CardContent(
      label: content.label,
      speechText: content.speechText,
      symbol: content.symbol,
      imagePath: content.imagePath,
      backgroundColor: content.backgroundColor,
      wordClass: content.wordClass,
      linkBoardId: target == null ? null : boardIds[target],
    );
  }
}

/// Confere um lote inteiro ANTES de gravar: nomes, grades, posições (cabem e
/// não se cobrem) e links. Lança [ArgumentError] (ou [RangeError]).
void checkNewBoards(List<NewBoard> boards) {
  for (final board in boards) {
    Board.checkName(board.name);
    Board.checkGrid(board.gridColumns, board.gridRows);
    final placed = <CardPlacement>[];
    for (final card in board.cards) {
      BoardLayout.requirePlaceable(
        card.placement,
        columns: board.gridColumns,
        rows: board.gridRows,
        others: placed,
      );
      placed.add(card.placement);
      final link = card.linkTo;
      if (link != null) RangeError.checkValidIndex(link, boards, 'linkTo');
    }
  }
}
