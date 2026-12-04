import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/editing/presentation/edit_lock_button.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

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

class _App {
  final _FakeFileIo files = _FakeFileIo();
  final EditModeController editMode = EditModeController();
  final InMemoryBoardRepository boards = InMemoryBoardRepository();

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
}) async {
  final app = _App();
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
  });
}
