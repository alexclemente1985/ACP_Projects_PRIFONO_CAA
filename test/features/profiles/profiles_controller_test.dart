import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/profiles/presentation/profiles_controller.dart';
import 'package:prifono_caa/features/settings/data/in_memory_settings_repository.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';

void main() {
  late InMemoryBoardRepository repository;
  late InMemorySettingsRepository storage;
  late SettingsController settings;
  late ProfilesController controller;

  setUp(() {
    repository = InMemoryBoardRepository();
    storage = InMemorySettingsRepository();
    settings = SettingsController(repository: storage);
    controller = ProfilesController(
      repository: repository,
      settings: settings,
    );
  });

  /// O app fechado e aberto de novo, sobre os mesmos dados.
  Future<ProfilesController> reopen() async {
    await repository.selectProfile(1);
    final again = SettingsController(repository: storage);
    await again.load();
    final reopened = ProfilesController(
      repository: repository,
      settings: again,
    );
    await reopened.load();
    return reopened;
  }

  test('com um perfil só, não há nome no título', () async {
    await controller.load();

    expect(controller.currentId, 1);
    expect(controller.current?.name, isEmpty);
    expect(controller.hasMany, isFalse);
  });

  test('criar passa a usar o perfil novo, também depois de reabrir', () async {
    await controller.load();
    var notified = 0;
    controller.addListener(() => notified++);

    final created = await controller.create('Ana');

    expect(controller.current, created);
    expect(controller.hasMany, isTrue);
    expect(notified, 1);
    expect((await reopen()).currentId, created.id);
  });

  test('trocar de perfil fica gravado', () async {
    await controller.load();
    await controller.create('Ana');

    await controller.select(1);

    expect((await reopen()).currentId, 1);
  });

  test('perfil gravado que não existe mais cai no primeiro', () async {
    await settings.setCurrentProfileId(42);

    await controller.load();

    expect(controller.currentId, 1);
  });

  test('renomear atualiza a lista', () async {
    await controller.load();

    await controller.rename(1, 'Léo');

    expect(controller.current?.name, 'Léo');
  });

  test('apagar o perfil em uso grava o que passou a valer', () async {
    await controller.load();
    final ana = await controller.create('Ana');
    await repository.createBoard(name: 'Casa');
    expect(await controller.boardCount(ana.id), 1);

    await controller.delete(ana.id);

    expect(controller.currentId, 1);
    expect(controller.hasMany, isFalse);
    expect((await reopen()).currentId, 1);
  });
}
