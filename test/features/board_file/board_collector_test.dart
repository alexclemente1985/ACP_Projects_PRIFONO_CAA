import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/board_file/domain/board_collector.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';

/// "Parque" (sem links), "Casa" → "Comidas" → "Frutas" → volta para "Casa".
Future<(InMemoryBoardRepository, Board)> _seed() async {
  final repository = InMemoryBoardRepository();
  await repository.createBoard(name: 'Parque');
  final home = await repository.createBoard(name: 'Casa');
  final food = await repository.createBoard(name: 'Comidas');
  final fruit = await repository.createBoard(name: 'Frutas');
  await repository.addCard(
    home.id,
    CardContent(label: 'Comer', linkBoardId: food.id, imagePath: '/foto.png'),
  );
  await repository.addCard(food.id, CardContent(linkBoardId: fruit.id));
  await repository.addCard(fruit.id, CardContent(linkBoardId: home.id));
  return (repository, home);
}

void main() {
  test('uma prancha leva as que alcança por link, com ela em primeiro',
      () async {
    final (repository, home) = await _seed();

    final boards = await collectBoards(repository, rootId: home.id);

    expect(boards.map((b) => b.name), ['Casa', 'Comidas', 'Frutas']);
    // O ciclo Frutas → Casa não trava e vira índice dentro do arquivo.
    expect(boards.map((b) => b.cards.single.linkTo), [1, 2, 0]);
    final first = boards.first.cards.single.content;
    expect(first.label, 'Comer');
    expect(first.linkBoardId, isNull);
    expect(first.imagePath, '/foto.png');
  });

  test('sem raiz, vão todas, na ordem da lista', () async {
    final (repository, _) = await _seed();

    final boards = await collectBoards(repository);

    expect(boards.map((b) => b.name), ['Parque', 'Casa', 'Comidas', 'Frutas']);
    expect(boards[1].cards.single.linkTo, 2);
  });

  test('os nomes de foto saem sem repetir, e podem ser trocados', () async {
    final repository = InMemoryBoardRepository();
    final board = await repository.createBoard(name: 'Casa');
    await repository.addCard(board.id, const CardContent(imagePath: 'a.jpg'));
    await repository.addCard(board.id, const CardContent(imagePath: 'a.jpg'));
    await repository.addCard(board.id, const CardContent(imagePath: 'b.jpg'));
    await repository.addCard(board.id, const CardContent(label: 'Sem foto'));

    final boards = await collectBoards(repository);

    expect(photoNamesOf(boards), {'a.jpg', 'b.jpg'});
    final renamed = withPhotoNames(boards, {'a.jpg': 'novo.jpg'});
    expect(
      renamed.single.cards.map((NewCard c) => c.content.imagePath),
      ['novo.jpg', 'novo.jpg', null, null],
    );
    expect(renamed.single.cards.map((NewCard c) => c.content.label).last, 'Sem foto');
  });

  test('prancha que não existe mais: nada', () async {
    final (repository, _) = await _seed();

    expect(await collectBoards(repository, rootId: 999), isEmpty);
  });

  test('nome repetido ganha número, sem diferenciar maiúsculas', () {
    NewBoard named(String name) {
      return NewBoard(name: name, gridColumns: 2, gridRows: 2);
    }

    final renamed = withUniqueNames(
      [named('Casa'), named('casa'), named('Escola')],
      ['CASA', 'Casa (2)'],
    );

    expect(renamed.map((b) => b.name), ['Casa (3)', 'casa (4)', 'Escola']);
  });

  test('nome do arquivo de uma prancha', () {
    expect(boardFileName('Casa: manhã?'), 'Casa manhã.privox');
    expect(boardFileName('💧'), 'prancha.privox');
  });

  test('nome do arquivo com todas as pranchas leva a data', () {
    expect(
      allBoardsFileName(DateTime(2026, 12, 4)),
      'privox-pranchas-2026-12-04.privox',
    );
  });
}
