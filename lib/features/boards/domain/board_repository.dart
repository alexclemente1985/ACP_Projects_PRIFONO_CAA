import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';
import 'package:prifono_caa/features/profiles/domain/profile_repository.dart';

/// Contrato de acesso a pranchas e cards. A UI só conhece esta interface.
///
/// As pranchas são separadas por perfil (ADR-052): listar, criar e importar
/// valem para o perfil atual ([currentProfileId]).
abstract interface class BoardRepository implements ProfileRepository {
  /// Pranchas do perfil atual, na ordem de exibição.
  Future<List<Board>> listBoards();

  /// Pranchas de TODOS os perfis. Só para a arrumação das imagens: quem
  /// mostra ou exporta pranchas usa [listBoards].
  Future<List<Board>> listAllBoards();

  /// Pranchas do perfil [profileId], na ordem de exibição, sem trocar o perfil
  /// em uso. Para o backup geral (ADR-074).
  Future<List<Board>> listBoardsOf(int profileId);

  Future<Board?> getBoard(int id);

  /// Cria ao final da lista. Lança [ArgumentError] se nome vazio ou grade
  /// fora de [Board.minGrid]..[Board.maxGrid].
  Future<Board> createBoard({
    required String name,
    int gridColumns = Board.defaultColumns,
    int gridRows = Board.defaultRows,
  });

  /// Atualiza nome e grade. Lança NotFoundException se não existir.
  ///
  /// NÃO confere se os cards cabem na nova grade: quem chama confere antes
  /// (o BoardsController, com `BoardLayout.cardsOutside`; ADR-025/042).
  Future<Board> updateBoard(Board board);

  /// Cria várias pranchas com os cards, ao final da lista e na ordem dada, com
  /// os links entre elas. É tudo ou nada: lote inválido lança [ArgumentError]
  /// sem gravar coisa alguma (ADR-054).
  Future<List<Board>> importBoards(List<NewBoard> boards);

  /// Restaura um backup (ADR-074): cria os [profiles] com as pranchas. Com
  /// [into], o primeiro vai para esse perfil que já existe (e o renomeia); os
  /// demais exigem nome. NÃO muda o perfil em uso. É tudo ou nada: lote
  /// inválido lança [ArgumentError] e [into] inexistente, NotFoundException.
  /// Devolve o id do perfil que recebeu o primeiro.
  Future<int> importProfiles(List<NewProfile> profiles, {int? into});

  /// Apaga a prancha e seus cards. Idempotente (apagar de novo não falha).
  Future<void> deleteBoard(int id);

  /// Cards da prancha em ordem de leitura: linha e, na mesma linha, coluna
  /// (ADR-042).
  Future<List<BoardCard>> listCards(int boardId);

  /// Adiciona um card. Lança NotFoundException se a prancha não existir.
  ///
  /// Sem [placement], o card (1×1) vai para a primeira célula livre em ordem
  /// de leitura; se não há célula livre, lança `BoardFullException`. Com
  /// [placement], ele precisa caber na grade e não cobrir outro card; senão
  /// lança [ArgumentError].
  Future<BoardCard> addCard(
    int boardId,
    CardContent content, {
    CardPlacement? placement,
  });

  /// Substitui o conteúdo (não mexe na posição). Lança NotFoundException se
  /// não existir.
  Future<BoardCard> updateCard(int cardId, CardContent content);

  /// Idempotente. A posição fica em branco; os outros cards não se mexem
  /// (ADR-042, regra e).
  Future<void> deleteCard(int cardId);

  /// Move o card para ([col], [row]) mantendo o tamanho. Pode deslizar sobre
  /// a própria área antiga. Lança NotFoundException se o card não existir e
  /// [ArgumentError] se não couber na grade ou cobrir outro card.
  Future<BoardCard> moveCard(
    int cardId, {
    required int col,
    required int row,
  });

  /// Troca de lugar dois cards da MESMA prancha: cada um assume o canto
  /// superior esquerdo do outro e mantém o próprio tamanho (ADR-042, regra a).
  /// Lança NotFoundException se algum não existir e [ArgumentError] se os ids
  /// forem iguais, as pranchas diferentes ou algum dos dois não couber.
  Future<void> swapCards(int cardIdA, int cardIdB);

  /// Muda a largura e a altura mantendo o canto superior esquerdo. Só consome
  /// posições em branco (ADR-042, regra c). Lança NotFoundException se o card
  /// não existir e [ArgumentError] se o tamanho for menor que 1×1, sair da
  /// grade ou cobrir outro card.
  Future<BoardCard> resizeCard(
    int cardId, {
    required int colSpan,
    required int rowSpan,
  });
}
