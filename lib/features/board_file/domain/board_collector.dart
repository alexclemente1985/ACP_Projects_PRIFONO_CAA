import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/board_repository.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';

/// As pranchas que vão para o arquivo (ADR-054). Sem [rootId], todas. Com ele,
/// a prancha e tudo o que ela alcança por link, com a raiz em primeiro. São as
/// do perfil em uso ou, com [profileId], as desse perfil (ADR-074).
///
/// O `imagePath` (nome da foto do card) acompanha o card; quem gera o arquivo
/// decide se as fotos vão (ADR-065).
Future<List<NewBoard>> collectBoards(
  BoardRepository repository, {
  int? rootId,
  int? profileId,
}) async {
  final all = profileId == null
      ? await repository.listBoards()
      : await repository.listBoardsOf(profileId);
  final byId = {for (final board in all) board.id: board};
  final cards = <int, List<BoardCard>>{};
  final pending = <int>[
    if (rootId == null) ...byId.keys else if (byId.containsKey(rootId)) rootId,
  ];
  while (pending.isNotEmpty) {
    final id = pending.removeLast();
    if (cards.containsKey(id)) continue;
    final found = await repository.listCards(id);
    cards[id] = found;
    for (final card in found) {
      final link = card.content.linkBoardId;
      if (link != null && byId.containsKey(link)) pending.add(link);
    }
  }

  final chosen = <Board>[
    if (rootId != null) ?byId[rootId],
    for (final board in all)
      if (board.id != rootId && cards.containsKey(board.id)) board,
  ];
  final indexOf = {for (var i = 0; i < chosen.length; i++) chosen[i].id: i};
  return [
    for (final board in chosen)
      NewBoard(
        name: board.name,
        gridColumns: board.gridColumns,
        gridRows: board.gridRows,
        cards: [
          for (final card in cards[board.id]!)
            NewCard(
              placement: card.placement,
              linkTo: indexOf[card.content.linkBoardId],
              content: CardContent(
                label: card.content.label,
                speechText: card.content.speechText,
                symbol: card.content.symbol,
                imagePath: card.content.imagePath,
                backgroundColor: card.content.backgroundColor,
                wordClass: card.content.wordClass,
              ),
            ),
        ],
      ),
  ];
}

/// Os nomes de foto usados pelas [boards], sem repetir.
Set<String> photoNamesOf(List<NewBoard> boards) {
  return {
    for (final board in boards)
      for (final card in board.cards) ?card.content.imagePath,
  };
}

/// As [boards] com cada `imagePath` trocado pelo nome em [renamed]; nome que
/// não está no mapa deixa o card sem foto.
List<NewBoard> withPhotoNames(
  List<NewBoard> boards,
  Map<String, String> renamed,
) {
  return [
    for (final board in boards)
      NewBoard(
        name: board.name,
        gridColumns: board.gridColumns,
        gridRows: board.gridRows,
        cards: [
          for (final card in board.cards)
            NewCard(
              placement: card.placement,
              linkTo: card.linkTo,
              content: CardContent(
                label: card.content.label,
                speechText: card.content.speechText,
                symbol: card.content.symbol,
                imagePath: renamed[card.content.imagePath],
                backgroundColor: card.content.backgroundColor,
                wordClass: card.content.wordClass,
              ),
            ),
        ],
      ),
  ];
}

/// Nome que já existe ganha "(2)", "(3)"… (sem diferenciar maiúsculas).
List<NewBoard> withUniqueNames(
  List<NewBoard> boards,
  Iterable<String> existing,
) {
  final taken = {for (final name in existing) name.trim().toLowerCase()};
  String free(String name) {
    var candidate = name;
    for (var n = 2; !taken.add(candidate.toLowerCase()); n++) {
      candidate = '$name ($n)';
    }
    return candidate;
  }

  return [for (final board in boards) board.renamed(free(board.name.trim()))];
}

/// Nome do arquivo de uma prancha: o mesmo do PDF, com outra extensão.
String boardFileName(String boardName) {
  final pdf = pdfFileName(boardName);
  return '${pdf.substring(0, pdf.length - '.pdf'.length)}.privox';
}

/// Nome do arquivo com todas as pranchas, com a data.
String allBoardsFileName(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return 'privox-pranchas-${date.year}-${two(date.month)}-${two(date.day)}'
      '.privox';
}
