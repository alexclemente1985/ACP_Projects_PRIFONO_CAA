import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/core/db/app_database.dart';
import 'package:prifono_caa/core/errors/not_found_exception.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/data/sqlite_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/board_repository.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Contrato dos perfis: as duas implementações precisam passar.
void _contract(Future<BoardRepository> Function() create) {
  late BoardRepository repository;

  setUp(() async => repository = await create());

  Future<List<String>> names() async =>
      [for (final board in await repository.listBoards()) board.name];

  test('começa com um perfil sem nome, em uso', () async {
    expect(await repository.listProfiles(), const [Profile(id: 1, name: '')]);
    expect(repository.currentProfileId, 1);
  });

  test('cria e renomeia sem mudar o perfil em uso', () async {
    final created = await repository.createProfile('  Ana  ');
    expect(created.name, 'Ana');
    expect(repository.currentProfileId, 1);

    await repository.renameProfile(1, 'Léo');

    final profiles = await repository.listProfiles();
    expect([for (final p in profiles) p.name], ['Léo', 'Ana']);
  });

  test('nome vazio e perfil inexistente são recusados', () async {
    await expectLater(repository.createProfile('  '), throwsArgumentError);
    await expectLater(repository.renameProfile(1, ''), throwsArgumentError);
    await expectLater(
      repository.renameProfile(99, 'X'),
      throwsA(isA<NotFoundException>()),
    );
    await expectLater(
      repository.selectProfile(99),
      throwsA(isA<NotFoundException>()),
    );
    expect(repository.currentProfileId, 1);
  });

  test('cada perfil vê só as próprias pranchas', () async {
    await repository.createBoard(name: 'Casa');
    final other = await repository.createProfile('B');
    await repository.selectProfile(other.id);
    expect(await names(), isEmpty);

    await repository.createBoard(name: 'Escola');
    await repository.importBoards(const [
      NewBoard(name: 'Parque', gridColumns: 2, gridRows: 2),
    ]);

    expect(await names(), ['Escola', 'Parque']);
    expect(await repository.countBoards(other.id), 2);
    expect(await repository.countBoards(1), 1);
    expect(await repository.listAllBoards(), hasLength(3));
    await repository.selectProfile(1);
    expect(await names(), ['Casa']);
  });

  test('apagar o perfil em uso leva pranchas e cards e volta ao outro',
      () async {
    await repository.createBoard(name: 'Casa');
    final other = await repository.createProfile('B');
    await repository.selectProfile(other.id);
    final board = await repository.createBoard(name: 'Escola');
    await repository.addCard(board.id, const CardContent(label: 'Oi'));

    await repository.deleteProfile(other.id);

    expect(repository.currentProfileId, 1);
    expect(await names(), ['Casa']);
    expect(await repository.getBoard(board.id), isNull);
    expect(await repository.listCards(board.id), isEmpty);
    expect(await repository.listProfiles(), hasLength(1));
  });

  test('apagar um perfil que não está em uso não troca o atual', () async {
    final other = await repository.createProfile('B');

    await repository.deleteProfile(other.id);
    await repository.deleteProfile(other.id); // de novo: nada acontece

    expect(repository.currentProfileId, 1);
    expect(await repository.listProfiles(), hasLength(1));
  });

  test('o último perfil não pode ser apagado', () async {
    await repository.createBoard(name: 'Casa');

    await expectLater(repository.deleteProfile(1), throwsStateError);

    expect(await names(), ['Casa']);
  });

  group('restaurar um backup (ADR-074)', () {
    const home = NewBoard(
      name: 'Casa',
      gridColumns: 2,
      gridRows: 2,
      cards: [
        NewCard(
          placement: CardPlacement(col: 0, row: 0),
          content: CardContent(label: 'Comer'),
          linkTo: 1,
        ),
      ],
    );
    const food = NewBoard(name: 'Comidas', gridColumns: 2, gridRows: 2);

    Future<List<String>> profileNames() async =>
        [for (final p in await repository.listProfiles()) p.name];

    test('o primeiro ocupa o perfil pedido e os outros são criados', () async {
      final first = await repository.importProfiles(
        const [
          NewProfile(name: '', boards: [home, food]),
          NewProfile(name: 'Ana', boards: [food]),
          NewProfile(name: 'Bia'),
        ],
        into: 1,
      );

      expect(first, 1);
      expect(repository.currentProfileId, 1);
      expect(await profileNames(), ['', 'Ana', 'Bia']);
      final boards = await repository.listBoards();
      expect([for (final b in boards) b.name], ['Casa', 'Comidas']);
      final card = (await repository.listCards(boards.first.id)).single;
      expect(card.content.linkBoardId, boards.last.id);
      final ana = (await repository.listProfiles())[1];
      expect(await repository.listBoardsOf(ana.id), hasLength(1));
      expect(repository.currentProfileId, 1);
    });

    test('sem perfil pedido, todos são novos', () async {
      await repository.createBoard(name: 'Escola');

      final first = await repository.importProfiles(const [
        NewProfile(name: 'Ana', boards: [food]),
      ]);

      expect(first, isNot(1));
      expect(await profileNames(), ['', 'Ana']);
      expect(await names(), ['Escola']);
      expect(await repository.countBoards(first), 1);
    });

    test('lote inválido não grava nada', () async {
      const overlapping = NewBoard(
        name: 'Ruim',
        gridColumns: 2,
        gridRows: 2,
        cards: [
          NewCard(
            placement: CardPlacement(col: 0, row: 0),
            content: CardContent(label: 'a'),
          ),
          NewCard(
            placement: CardPlacement(col: 0, row: 0),
            content: CardContent(label: 'b'),
          ),
        ],
      );

      await expectLater(
        repository.importProfiles(const [
          NewProfile(name: 'Ana', boards: [food]),
          NewProfile(name: 'Bia', boards: [overlapping]),
        ]),
        throwsArgumentError,
      );
      await expectLater(
        repository.importProfiles(const [NewProfile(name: '')]),
        throwsArgumentError,
      );
      await expectLater(
        repository.importProfiles(const []),
        throwsArgumentError,
      );
      await expectLater(
        repository.importProfiles(
          const [NewProfile(name: 'Ana', boards: [food])],
          into: 99,
        ),
        throwsA(isA<NotFoundException>()),
      );

      expect(await profileNames(), ['']);
      expect(await repository.listAllBoards(), isEmpty);
    });
  });
}

void main() {
  setUpAll(sqfliteFfiInit);

  group('perfis em memória', () {
    _contract(() async => InMemoryBoardRepository());
  });

  group('perfis no SQLite', () {
    _contract(() async {
      final database = await AppDatabase.open(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      addTearDown(database.close);
      return SqliteBoardRepository(database.db);
    });
  });
}
