import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/editing/presentation/edit_lock_button.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

import '../../support/photo_fakes.dart';
import '../../support/unlock_edit_mode.dart';

class _FakeFileIo implements BoardFileIo {
  final List<({String fileName, Uint8List bytes})> saved = [];

  /// O que a janela de salvar responde.
  bool accept = true;
  Exception? saveFailure;

  /// O que a janela de abrir devolve (`null` = desistiu).
  Uint8List? toPick;

  /// Roda enquanto a janela de abrir está "na tela".
  VoidCallback? whilePicking;

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final error = saveFailure;
    if (error != null) throw error;
    saved.add((fileName: fileName, bytes: bytes));
    return accept;
  }

  @override
  Future<Uint8List?> pick() async {
    whilePicking?.call();
    return toPick;
  }
}

/// Repositório cuja importação sempre falha, para ver as fotos serem
/// devolvidas.
class _FailingImportBoards extends InMemoryBoardRepository {
  @override
  Future<List<Board>> importBoards(List<NewBoard> boards) async {
    throw Exception('banco indisponível');
  }
}

class _App {
  _App({InMemoryBoardRepository? boards})
      : boards = boards ?? InMemoryBoardRepository();

  final _FakeFileIo files = _FakeFileIo();
  final EditModeController editMode = EditModeController();
  final FakePhotoStore photos = FakePhotoStore();
  final InMemoryBoardRepository boards;

  Future<List<String>> names() async {
    return [for (final board in await boards.listBoards()) board.name];
  }
}

/// Sobe o app com "Casa" (que abre "Comidas"), "Comidas" e "Parque", ou sem
/// pranchas (`seed: false`). A rede das imagens está sempre fora do ar.
Future<_App> _pumpApp(
  WidgetTester tester, {
  bool editing = true,
  bool seed = true,
  InMemoryBoardRepository? boards,
}) async {
  final app = _App(boards: boards);
  if (seed) {
    final home = await app.boards.createBoard(name: 'Casa');
    final food = await app.boards.createBoard(name: 'Comidas');
    await app.boards.createBoard(name: 'Parque');
    await app.boards.addCard(
      home.id,
      CardContent(label: 'Comer', linkBoardId: food.id),
    );
  }
  final provider = ArasaacProvider(
    client: MockClient((_) async => http.Response('[]', 404)),
  );
  final root = Directory.systemTemp.createTempSync('privox_file_');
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
  if (editing) await unlockEditMode(tester);
  return app;
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Mais opções de Casa'));
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Ajustes'));
  await tester.pumpAndSettle();
}

/// Abre o menu "Arquivo de pranchas" do cabeçalho.
Future<void> _openFiles(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Arquivo de pranchas'));
  await tester.pumpAndSettle();
}

Future<void> _fromHeader(WidgetTester tester, String item) async {
  await _openFiles(tester);
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
}

Uint8List _incoming({SymbolRef? symbol}) {
  return BoardFileCodec.encode(
    [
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
    licenseText: 'licença',
  );
}

const _picture = SymbolRef(source: SymbolRef.arasaac, id: '2265');

final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

/// Põe um card com foto em "Casa" e a foto no "disco" falso.
Future<void> _addPhotoCard(_App app, String name, {Uint8List? bytes}) async {
  final home = (await app.boards.listBoards()).firstWhere(
    (board) => board.name == 'Casa',
  );
  await app.boards.addCard(home.id, CardContent(label: 'Foto', imagePath: name));
  if (bytes != null) app.photos.files[name] = bytes;
}

/// O texto de licença que está dentro do arquivo salvo.
String _licenseOf(Uint8List bytes) {
  final entry = ZipDecoder().decodeBytes(bytes).findFile(
    BoardFileCodec.licenseEntry,
  )!;
  return utf8.decode(entry.readBytes()!);
}

const _photoName = '11111111111111111111111111111111.jpg';
// Em ordem alfabética: o arquivo guarda as fotos assim, e os testes contam
// com isso para prever os nomes novos.
const _otherName = '22222222222222222222222222222222.jpg';

/// Arquivo com uma prancha "Fotos" cujos cards usam [names], com as fotos.
Uint8List _incomingWithPhotos(List<String> names) {
  return BoardFileCodec.encode(
    [
      NewBoard(
        name: 'Fotos',
        gridColumns: 4,
        gridRows: 2,
        cards: [
          for (var i = 0; i < names.length; i++)
            NewCard(
              placement: CardPlacement(col: i, row: 0),
              content: CardContent(label: 'F$i', imagePath: names[i]),
            ),
        ],
      ),
    ],
    licenseText: 'licença',
    photos: {for (final name in names) name: _jpeg},
  );
}


void main() {
  group('exportar', () {
    testWidgets('o menu tem Exportar arquivo antes de Excluir', (tester) async {
      await _pumpApp(tester);

      await _openMenu(tester);

      final tops = [
        for (final item in ['Compartilhar PDF', 'Exportar arquivo', 'Excluir'])
          tester.getTopLeft(find.text(item)).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
    });

    testWidgets('a prancha vai com as ligadas e com a licença', (tester) async {
      final app = await _pumpApp(tester);

      await _openMenu(tester);
      await tester.tap(find.text('Exportar arquivo'));
      await tester.pumpAndSettle();

      final file = app.files.saved.single;
      expect(file.fileName, 'Casa.privox');
      expect(
        BoardFileCodec.decode(file.bytes).map((b) => b.name),
        ['Casa', 'Comidas'],
      );
      expect(find.text('Arquivo salvo com 2 pranchas.'), findsOneWidget);
    });

    testWidgets('desistir na janela de salvar não mostra aviso', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      app.files.accept = false;

      await _openMenu(tester);
      await tester.tap(find.text('Exportar arquivo'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('falha ao salvar mostra aviso', (tester) async {
      final app = await _pumpApp(tester);
      app.files.saveFailure = Exception('disco cheio');

      await _openMenu(tester);
      await tester.tap(find.text('Exportar arquivo'));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível salvar o arquivo. Tente novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('cabeçalho: exportar todas', (tester) async {
      final app = await _pumpApp(tester);

      await _fromHeader(tester, 'Exportar todas as pranchas');

      final file = app.files.saved.single;
      expect(
        file.fileName,
        matches(r'^privox-pranchas-\d{4}-\d{2}-\d{2}\.privox$'),
      );
      expect(BoardFileCodec.decode(file.bytes), hasLength(3));
    });

    group('com fotos', () {
      Future<void> exportCasa(WidgetTester tester) async {
        await _openMenu(tester);
        await tester.tap(find.text('Exportar arquivo'));
        await tester.pumpAndSettle();
      }

      testWidgets('sem foto nos cards, não pergunta nada', (tester) async {
        final app = await _pumpApp(tester);

        await exportCasa(tester);

        expect(find.text('Incluir as fotos?'), findsNothing);
        expect(app.files.saved, hasLength(1));
      });

      testWidgets('foto que sumiu do aparelho: não pergunta', (tester) async {
        final app = await _pumpApp(tester);
        await _addPhotoCard(app, _photoName); // sem bytes no "disco"

        await exportCasa(tester);

        expect(find.text('Incluir as fotos?'), findsNothing);
        expect(app.files.saved, hasLength(1));
      });

      testWidgets('Incluir fotos: versão 2 com a foto e a licença dela', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        await _addPhotoCard(app, _photoName, bytes: _jpeg);

        await exportCasa(tester);
        expect(find.text('Incluir as fotos?'), findsOneWidget);
        expect(
          find.textContaining(
            'O arquivo terá 1 foto própria, contando as das pranchas ligadas.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('não tem senha'), findsOneWidget);
        await tester.tap(find.text('Incluir fotos'));
        await tester.pumpAndSettle();

        final bytes = app.files.saved.single.bytes;
        final file = BoardFileCodec.decodeFile(bytes);
        expect(file.photos, {_photoName: _jpeg});
        expect(_licenseOf(bytes), contains('Não são pictogramas do ARASAAC'));
        expect(find.text('Arquivo salvo com 2 pranchas.'), findsOneWidget);
      });

      testWidgets('Sem fotos: versão 1, sem a foto e sem o texto dela', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        await _addPhotoCard(app, _photoName, bytes: _jpeg);

        await exportCasa(tester);
        await tester.tap(find.text('Sem fotos'));
        await tester.pumpAndSettle();

        final bytes = app.files.saved.single.bytes;
        expect(BoardFileCodec.decodeFile(bytes).photos, isEmpty);
        expect(
          ZipDecoder().decodeBytes(bytes).map((e) => e.name),
          isNot(contains('fotos/$_photoName')),
        );
        expect(_licenseOf(bytes), isNot(contains('Não são pictogramas')));
      });

      testWidgets('Cancelar não salva nada', (tester) async {
        final app = await _pumpApp(tester);
        await _addPhotoCard(app, _photoName, bytes: _jpeg);

        await exportCasa(tester);
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();

        expect(app.files.saved, isEmpty);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('foto grande demais: oferece exportar sem as fotos', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        final big = Uint8List(BoardFileCodec.maxPhotoBytes + 1)
          ..setRange(0, 3, [0xFF, 0xD8, 0xFF]);
        await _addPhotoCard(app, _photoName, bytes: big);

        await exportCasa(tester);
        await tester.tap(find.text('Incluir fotos'));
        await tester.pumpAndSettle();
        expect(find.textContaining('passa do limite de 40 MB'), findsOneWidget);
        expect(app.files.saved, isEmpty);
        await tester.tap(find.text('Sem fotos'));
        await tester.pumpAndSettle();

        final file = BoardFileCodec.decodeFile(app.files.saved.single.bytes);
        expect(file.photos, isEmpty);
      });

      testWidgets('foto grande demais: Cancelar não salva', (tester) async {
        final app = await _pumpApp(tester);
        final big = Uint8List(BoardFileCodec.maxPhotoBytes + 1)
          ..setRange(0, 3, [0xFF, 0xD8, 0xFF]);
        await _addPhotoCard(app, _photoName, bytes: big);

        await exportCasa(tester);
        await tester.tap(find.text('Incluir fotos'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();

        expect(app.files.saved, isEmpty);
      });
    });
  });

  group('cabeçalho (E8-4)', () {
    testWidgets('em uso, não há o botão do arquivo', (tester) async {
      await _pumpApp(tester, editing: false);

      expect(find.byTooltip('Arquivo de pranchas'), findsNothing);
    });

    testWidgets('em edição, fica antes do cadeado e dos Ajustes', (
      tester,
    ) async {
      await _pumpApp(tester);

      final lefts = [
        for (final finder in [
          find.byTooltip('Arquivo de pranchas'),
          find.byType(EditLockButton),
          find.byTooltip('Ajustes'),
        ])
          tester.getCenter(finder).dx,
      ];
      expect(lefts, orderedEquals([...lefts]..sort()));
    });

    testWidgets('o menu tem Importar e Exportar todas, nesta ordem', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _openFiles(tester);

      expect(
        tester.getTopLeft(find.text('Importar pranchas')).dy,
        lessThan(
          tester.getTopLeft(find.text('Exportar todas as pranchas')).dy,
        ),
      );
    });

    testWidgets('travar a edição fecha o menu e tira o botão', (tester) async {
      final app = await _pumpApp(tester);
      await _openFiles(tester);

      app.editMode.lock();
      await tester.pumpAndSettle();

      expect(find.text('Importar pranchas'), findsNothing);
      expect(find.byTooltip('Arquivo de pranchas'), findsNothing);
    });

    testWidgets('os Ajustes não têm mais a parte do arquivo', (tester) async {
      await _pumpApp(tester);

      await _openSettings(tester);

      expect(find.text('Arquivo de pranchas'), findsNothing);
      expect(find.text('Importar pranchas'), findsNothing);
    });
  });

  group('importar', () {
    testWidgets('acrescenta e numera o nome repetido', (tester) async {
      final app = await _pumpApp(tester);
      app.files.toPick = _incoming();

      await _fromHeader(tester, 'Importar pranchas');

      expect(await app.names(), ['Casa', 'Comidas', 'Parque', 'Casa (2)']);
      expect(find.text('Casa (2)'), findsOneWidget);
      expect(find.text('1 prancha importada.'), findsOneWidget);
    });

    testWidgets('conclui mesmo se a janela de arquivos travar a edição', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      app.files
        ..toPick = _incoming()
        ..whilePicking = app.editMode.lock;

      await _fromHeader(tester, 'Importar pranchas');

      expect(app.editMode.isEditing, isFalse);
      expect(find.text('Casa (2)'), findsOneWidget);
    });

    testWidgets('num app sem pranchas, dá para importar', (tester) async {
      final app = await _pumpApp(tester, seed: false);
      app.files.toPick = _incoming();

      await _fromHeader(tester, 'Importar pranchas');

      expect(await app.names(), ['Casa']);
      expect(find.text('Casa'), findsOneWidget);
    });

    testWidgets('desistir de escolher não muda nada', (tester) async {
      final app = await _pumpApp(tester);

      await _fromHeader(tester, 'Importar pranchas');

      expect(await app.names(), hasLength(3));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('arquivo inválido: avisa e não muda nada', (tester) async {
      final app = await _pumpApp(tester);
      app.files.toPick = Uint8List.fromList([1, 2, 3]);

      await _fromHeader(tester, 'Importar pranchas');

      expect(await app.names(), hasLength(3));
      expect(
        find.textContaining('não é um arquivo de pranchas do Privox'),
        findsOneWidget,
      );
    });

    testWidgets('falta pictograma: Cancelar não importa', (tester) async {
      final app = await _pumpApp(tester);
      app.files.toPick = _incoming(symbol: _picture);

      await _fromHeader(tester, 'Importar pranchas');
      expect(find.text('Faltam pictogramas'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(await app.names(), hasLength(3));
    });

    testWidgets('falta pictograma: Importar assim mesmo grava o id', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      app.files.toPick = _incoming(symbol: _picture);

      await _fromHeader(tester, 'Importar pranchas');
      await tester.tap(find.text('Importar assim mesmo'));
      await tester.pumpAndSettle();

      final imported = (await app.boards.listBoards()).last;
      final card = (await app.boards.listCards(imported.id)).single;
      expect(card.content.symbol, _picture);
    });

    group('com fotos', () {
      Future<List<String>> importedPhotos(_App app) async {
        final imported = (await app.boards.listBoards()).last;
        return [
          for (final card in await app.boards.listCards(imported.id))
            ?card.content.imagePath,
        ];
      }

      testWidgets('grava as fotos com nomes novos e liga os cards', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        app.files.toPick = _incomingWithPhotos([_photoName, _otherName]);

        await _fromHeader(tester, 'Importar pranchas');

        final fresh = [FakePhotoStore.nameOf(0), FakePhotoStore.nameOf(1)];
        expect(app.photos.saved, fresh);
        expect(app.photos.files[fresh.first], _jpeg);
        expect(await importedPhotos(app), fresh);
        expect(find.text('1 prancha importada.'), findsOneWidget);
      });

      testWidgets('a mesma foto em dois cards vira uma foto só', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        app.files.toPick = _incomingWithPhotos([_photoName, _photoName]);

        await _fromHeader(tester, 'Importar pranchas');

        expect(app.photos.saved, hasLength(1));
        expect(await importedPhotos(app), [
          FakePhotoStore.nameOf(0),
          FakePhotoStore.nameOf(0),
        ]);
      });

      testWidgets('falha ao gravar uma foto: nada entra e as fotos saem', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        app.photos.failSaveAfter = 1;
        app.files.toPick = _incomingWithPhotos([_photoName, _otherName]);

        await _fromHeader(tester, 'Importar pranchas');

        expect(await app.names(), hasLength(3));
        expect(app.photos.files, isEmpty);
        expect(app.photos.deleted, [FakePhotoStore.nameOf(0)]);
        expect(
          find.text('Não foi possível importar. Nada foi alterado.'),
          findsOneWidget,
        );
      });

      testWidgets('falha ao gravar as pranchas: as fotos saem', (tester) async {
        final app = await _pumpApp(tester, boards: _FailingImportBoards());
        app.files.toPick = _incomingWithPhotos([_photoName, _otherName]);

        await _fromHeader(tester, 'Importar pranchas');

        expect(app.photos.files, isEmpty);
        expect(app.photos.deleted, hasLength(2));
        expect(
          find.text('Não foi possível importar. Nada foi alterado.'),
          findsOneWidget,
        );
      });

      testWidgets('Cancelar na falta de pictograma não grava foto', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        app.files.toPick = BoardFileCodec.encode(
          [
            const NewBoard(
              name: 'Fotos',
              gridColumns: 2,
              gridRows: 2,
              cards: [
                NewCard(
                  placement: CardPlacement(col: 0, row: 0),
                  content: CardContent(symbol: _picture, imagePath: _photoName),
                ),
              ],
            ),
          ],
          licenseText: 'licença',
          photos: {_photoName: _jpeg},
        );

        await _fromHeader(tester, 'Importar pranchas');
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();

        expect(app.photos.saved, isEmpty);
        expect(await app.names(), hasLength(3));
      });

      testWidgets('arquivo sem fotos não mexe na pasta de fotos', (
        tester,
      ) async {
        final app = await _pumpApp(tester);
        app.files.toPick = _incoming();

        await _fromHeader(tester, 'Importar pranchas');

        expect(app.photos.saved, isEmpty);
        expect(app.photos.deleted, isEmpty);
      });
    });
  });
}
