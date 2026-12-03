import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/theme/brand_tokens.dart';
import 'package:prifono_caa/features/board_pdf/presentation/board_sheet_assembler.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/boards/presentation/card_colors.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// Só a assinatura de um PNG: basta para o cache aceitar o arquivo.
final Uint8List _png = Uint8List.fromList(
  [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3],
);

CardContent _withSymbol(String id, {String source = SymbolRef.arasaac}) {
  return CardContent(label: id, symbol: SymbolRef(source: source, id: id));
}

void main() {
  late Directory root;
  late int calls;

  setUp(() {
    root = Directory.systemTemp.createTempSync('privox_sheet_');
    calls = 0;
  });

  tearDown(() => root.deleteSync(recursive: true));

  /// Cache de imagens cuja "rede" responde com [reply] (a 1ª chamada é 1).
  SymbolImageStore storeWith(http.Response Function(int call) reply) {
    return SymbolImageStore(
      root: root,
      provider: ArasaacProvider(
        client: MockClient((_) async => http.Response('[]', 404)),
      ),
      client: MockClient((_) async => reply(++calls)),
    );
  }

  http.Response offline(int call) => throw http.ClientException('sem rede');

  Future<AssembledSheet> assemble(
    SymbolImageStore store,
    List<CardContent> contents,
  ) async {
    final repository = InMemoryBoardRepository();
    final board = await repository.createBoard(
      name: 'Casa',
      gridColumns: 5,
      gridRows: 2,
    );
    for (final content in contents) {
      await repository.addCard(board.id, content);
    }
    return BoardSheetAssembler(store).assemble(
      board,
      await repository.listCards(board.id),
    );
  }

  Future<void> save(SymbolImageStore store, String id) async {
    final file = store.fileFor(SymbolRef(source: SymbolRef.arasaac, id: id));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(_png);
  }

  test('mantém a prancha; card sem símbolo não vai à rede', () async {
    final result = await assemble(storeWith(offline), const [
      CardContent(label: 'Água'),
      CardContent(label: 'Sim'),
    ]);

    expect(result.missingImages, 0);
    expect(calls, 0);
    expect(result.sheet.name, 'Casa');
    expect(result.sheet.columns, 5);
    expect(result.sheet.rows, 2);
    expect(result.sheet.cells.map((c) => c.label), ['Água', 'Sim']);
    expect(
      result.sheet.cells.last.placement,
      const CardPlacement(col: 1, row: 0),
    );
    expect(result.sheet.cells.first.image, isNull);
  });

  test('o papel é claro; a classe e a cor antiga continuam valendo', () async {
    final result = await assemble(storeWith(offline), const [
      CardContent(label: 'Comum'),
      CardContent(label: 'Água', wordClass: WordClass.noun),
      CardContent(label: 'Antigo', backgroundColor: 0xFF122A30),
    ]);
    final [plain, noun, legacy] = result.sheet.cells;

    expect(plain.backgroundArgb, BrandColors.branco.toARGB32());
    expect(plain.foregroundArgb, BrandColors.tinta.toARGB32());
    expect(
      noun.backgroundArgb,
      CardColors.forWordClass(WordClass.noun).toARGB32(),
    );
    expect(legacy.backgroundArgb, 0xFF122A30);
    expect(legacy.foregroundArgb, BrandColors.branco.toARGB32());
  });

  test('usa a imagem guardada no aparelho sem ir à rede', () async {
    final store = storeWith(offline);
    await save(store, '101');

    final result = await assemble(store, [_withSymbol('101')]);

    expect(result.missingImages, 0);
    expect(calls, 0);
    expect(result.sheet.cells.single.image, _png);
  });

  test('baixa a imagem que falta', () async {
    final store = storeWith((_) => http.Response.bytes(_png, 200));

    final result = await assemble(store, [_withSymbol('101')]);

    expect(result.missingImages, 0);
    expect(calls, 1);
    expect(result.sheet.cells.single.image, _png);
  });

  test('sem internet desiste após 3 falhas, mas usa o que tem', () async {
    final store = storeWith(offline);
    await save(store, '105');

    final result = await assemble(store, [
      for (final id in ['101', '102', '103', '104', '105']) _withSymbol(id),
    ]);

    expect(calls, BoardSheetAssembler.maxDownloadFailures);
    expect(result.missingImages, 4);
    expect(result.sheet.cells.last.image, _png);
  });

  test('uma falha isolada não impede as outras imagens', () async {
    final store = storeWith(
      (call) => call == 1
          ? http.Response('', 404)
          : http.Response.bytes(_png, 200),
    );

    final result = await assemble(store, [
      for (final id in ['101', '102', '103']) _withSymbol(id),
    ]);

    expect(calls, 3);
    expect(result.missingImages, 1);
    expect(result.sheet.cells.first.image, isNull);
    expect(result.sheet.cells.last.image, _png);
  });

  test('símbolo de fonte desconhecida vira card sem figura', () async {
    final result = await assemble(
      storeWith(offline),
      [_withSymbol('1', source: 'outra')],
    );

    expect(calls, 0);
    expect(result.missingImages, 1);
    expect(result.sheet.cells.single.image, isNull);
  });
}
