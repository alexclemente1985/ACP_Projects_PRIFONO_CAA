import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/board_file/domain/full_backup_codec.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

import '../../support/photo_fakes.dart';
import '../../support/unlock_edit_mode.dart';

// BACKUP DE TODOS OS PERFIS NA TELA DE PRANCHAS (ADR-074).

const _photo = '11111111111111111111111111111111.jpg';
final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

class _FakeFileIo implements BoardFileIo {
  final List<({String fileName, Uint8List bytes})> saved = [];
  Uint8List? toPick;
  VoidCallback? whilePicking;

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String fileName,
  }) async {
    saved.add((fileName: fileName, bytes: bytes));
    return true;
  }

  @override
  Future<Uint8List?> pick() async {
    whilePicking?.call();
    return toPick;
  }
}

class _FailingRestore extends InMemoryBoardRepository {
  @override
  Future<int> importProfiles(List<NewProfile> profiles, {int? into}) async {
    throw Exception('banco indisponível');
  }
}

class _App {
  _App(this.boards);

  final InMemoryBoardRepository boards;
  final _FakeFileIo files = _FakeFileIo();
  final EditModeController editMode = EditModeController();
  final FakePhotoStore photos = FakePhotoStore();

  Future<List<String>> profileNames() async =>
      [for (final p in await boards.listProfiles()) p.name];
}

/// Sobe o app em edição. A rede das imagens está sempre fora do ar.
Future<_App> _pumpApp(
  WidgetTester tester, {
  InMemoryBoardRepository? boards,
}) async {
  final app = _App(boards ?? InMemoryBoardRepository());
  final provider = ArasaacProvider(
    client: MockClient((_) async => http.Response('[]', 404)),
  );
  final root = Directory.systemTemp.createTempSync('privox_backup_');
  addTearDown(() => root.deleteSync(recursive: true));

  await tester.pumpWidget(
    AppScope(
      settings: SettingsController(),
      boards: app.boards,
      symbols: provider,
      symbolImages: SymbolImageStore(
        root: root,
        provider: provider,
        client: MockClient((_) async => throw http.ClientException('sem rede')),
      ),
      editMode: app.editMode,
      boardFiles: app.files,
      photos: app.photos,
      child: const PrifonoApp(),
    ),
  );
  await tester.pumpAndSettle();
  await unlockEditMode(tester);
  return app;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fromHeader(WidgetTester tester, String item) async {
  await _tap(tester, find.byTooltip('Arquivo de pranchas'));
  await _tap(tester, find.text(item));
}

Future<void> _export(WidgetTester tester) =>
    _fromHeader(tester, 'Backup de todos os perfis');

Future<void> _restore(WidgetTester tester) async {
  await _fromHeader(tester, 'Importar pranchas');
  expect(find.text('Restaurar backup?'), findsOneWidget);
  await _tap(tester, find.widgetWithText(FilledButton, 'Restaurar'));
}

Uint8List _backup({SymbolRef? symbol}) {
  return FullBackupCodec.encode(
    [
      NewProfile(
        name: '',
        boards: [
          NewBoard(
            name: 'Casa',
            gridColumns: 2,
            gridRows: 2,
            cards: [
              NewCard(
                placement: const CardPlacement(col: 0, row: 0),
                content: CardContent(label: 'Água', symbol: symbol),
              ),
            ],
          ),
        ],
      ),
      const NewProfile(
        name: 'Ana',
        boards: [
          NewBoard(
            name: 'Escola',
            gridColumns: 2,
            gridRows: 2,
            cards: [
              NewCard(
                placement: CardPlacement(col: 0, row: 0),
                content: CardContent(label: 'Foto', imagePath: _photo),
              ),
            ],
          ),
        ],
      ),
    ],
    licenseText: 'licença',
    photos: {_photo: _jpeg},
  );
}

/// Um perfil "Perfil 1" com "Casa" e um perfil "Ana" com "Escola" e uma foto.
Future<void> _seed(_App app) async {
  await app.boards.createBoard(name: 'Casa');
  final ana = await app.boards.createProfile('Ana');
  await app.boards.selectProfile(ana.id);
  final school = await app.boards.createBoard(name: 'Escola');
  await app.boards.addCard(
    school.id,
    const CardContent(label: 'Foto', imagePath: _photo),
  );
  await app.boards.selectProfile(1);
  app.photos.files[_photo] = _jpeg;
}

void main() {
  group('salvar', () {
    testWidgets('leva todos os perfis, não só o que está em uso', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      await _seed(app);

      await _export(tester);
      expect(
        find.textContaining('os nomes dos 2 perfis'),
        findsOneWidget,
      );
      expect(find.textContaining('não tem senha'), findsOneWidget);
      expect(find.textContaining('Há 1 foto própria'), findsOneWidget);
      await _tap(tester, find.text('Incluir fotos'));

      final file = app.files.saved.single;
      expect(
        file.fileName,
        matches(r'^privox-backup-\d{4}-\d{2}-\d{2}\.privox$'),
      );
      final read = FullBackupCodec.tryDecode(file.bytes)!;
      expect([for (final p in read) p.profile.name], ['', 'Ana']);
      expect(read.last.photos, {_photo: _jpeg});
      expect(app.boards.currentProfileId, 1);
      expect(find.text('Backup salvo com 2 perfis.'), findsOneWidget);
    });

    testWidgets('Sem fotos', (tester) async {
      final app = await _pumpApp(tester);
      await _seed(app);

      await _export(tester);
      await _tap(tester, find.text('Sem fotos'));

      final read = FullBackupCodec.tryDecode(app.files.saved.single.bytes)!;
      expect(read.last.photos, isEmpty);
    });

    testWidgets('sem foto, confirma antes de salvar', (tester) async {
      final app = await _pumpApp(tester);
      await app.boards.createBoard(name: 'Casa');

      await _export(tester);
      expect(app.files.saved, isEmpty);
      expect(find.textContaining('o nome do perfil'), findsOneWidget);
      await _tap(tester, find.text('Salvar backup'));

      expect(app.files.saved, hasLength(1));
    });

    testWidgets('Cancelar não salva', (tester) async {
      final app = await _pumpApp(tester);
      await _seed(app);

      await _export(tester);
      await _tap(tester, find.text('Cancelar'));

      expect(app.files.saved, isEmpty);
    });

    testWidgets('sem nenhuma prancha, avisa', (tester) async {
      final app = await _pumpApp(tester);

      await _export(tester);

      expect(app.files.saved, isEmpty);
      expect(
        find.text('Ainda não há pranchas para exportar.'),
        findsOneWidget,
      );
    });
  });

  group('restaurar', () {
    testWidgets('num app novo, fica igual ao antigo', (tester) async {
      final app = await _pumpApp(tester);
      app.files.toPick = _backup();

      await _restore(tester);

      expect(await app.profileNames(), ['', 'Ana']);
      expect(app.boards.currentProfileId, 1);
      expect(find.text('Casa'), findsOneWidget);
      expect(find.text('Escola'), findsNothing);
      expect(find.text('Pranchas · Perfil 1'), findsOneWidget);
      expect(find.text('2 perfis restaurados.'), findsOneWidget);
      final fresh = FakePhotoStore.nameOf(0);
      expect(app.photos.saved, [fresh]);
      final ana = (await app.boards.listProfiles()).last;
      final school = (await app.boards.listBoardsOf(ana.id)).single;
      final card = (await app.boards.listCards(school.id)).single;
      expect(card.content.imagePath, fresh);
    });

    testWidgets('com pranchas no aparelho, só acrescenta', (tester) async {
      final app = await _pumpApp(tester);
      await app.boards.createBoard(name: 'Minha');
      app.files.toPick = _backup();

      await _restore(tester);

      expect(await app.profileNames(), ['', 'Perfil 1 (2)', 'Ana']);
      expect(await app.boards.listBoardsOf(1), hasLength(1));
      // Passa a mostrar o primeiro perfil restaurado.
      expect(find.text('Pranchas · Perfil 1 (2)'), findsOneWidget);
    });

    testWidgets('Cancelar não muda nada', (tester) async {
      final app = await _pumpApp(tester);
      app.files.toPick = _backup();

      await _fromHeader(tester, 'Importar pranchas');
      await _tap(tester, find.text('Cancelar'));

      expect(await app.profileNames(), ['']);
      expect(app.photos.saved, isEmpty);
    });

    testWidgets('conclui mesmo se a janela de arquivos travar a edição', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      app.files
        ..toPick = _backup()
        ..whilePicking = app.editMode.lock;

      await _restore(tester);

      expect(app.editMode.isEditing, isFalse);
      expect(await app.profileNames(), ['', 'Ana']);
    });

    testWidgets('falta pictograma: Cancelar não restaura', (tester) async {
      final app = await _pumpApp(tester);
      app.files.toPick = _backup(
        symbol: const SymbolRef(source: SymbolRef.arasaac, id: '2265'),
      );

      await _restore(tester);
      expect(find.text('Faltam pictogramas'), findsOneWidget);
      await _tap(tester, find.text('Cancelar'));

      expect(await app.profileNames(), ['']);
      expect(app.photos.saved, isEmpty);
    });

    testWidgets('falha ao gravar: nada entra e as fotos saem', (tester) async {
      final app = await _pumpApp(tester, boards: _FailingRestore());
      app.files.toPick = _backup();

      await _restore(tester);

      expect(await app.profileNames(), ['']);
      expect(app.photos.files, isEmpty);
      expect(app.photos.deleted, hasLength(1));
      expect(
        find.text('Não foi possível importar. Nada foi alterado.'),
        findsOneWidget,
      );
    });
  });
}
