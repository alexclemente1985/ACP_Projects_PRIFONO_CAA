import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

const _license = 'Licença de teste (CC BY-NC-SA).';

const _boards = [
  NewBoard(
    name: 'Casa',
    gridColumns: 4,
    gridRows: 3,
    cards: [
      NewCard(
        placement: CardPlacement(col: 1, row: 0, colSpan: 2, rowSpan: 2),
        linkTo: 1,
        content: CardContent(
          label: 'Água',
          speechText: 'quero água',
          symbol: SymbolRef(source: SymbolRef.arasaac, id: '2265', locale: 'br'),
          backgroundColor: 0xFF112233,
          wordClass: WordClass.noun,
        ),
      ),
      NewCard(
        placement: CardPlacement(col: 0, row: 2),
        content: CardContent(label: 'Oi'),
      ),
    ],
  ),
  NewBoard(name: 'Comidas', gridColumns: 2, gridRows: 2),
];

Uint8List _zip(Map<String, String> entries) {
  final archive = Archive();
  for (final MapEntry(key: name, value: content) in entries.entries) {
    final data = utf8.encode(content);
    archive.addFile(ArchiveFile(name, data.length, data));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Uint8List _file(Object? json) {
  return _zip({BoardFileCodec.boardsEntry: jsonEncode(json)});
}

Map<String, Object?> _root({
  int version = 1,
  String format = BoardFileCodec.format,
  List<Object?>? boards,
}) {
  return {
    'format': format,
    'version': version,
    'boards': boards ?? [_board()],
  };
}

Map<String, Object?> _board({List<Object?> cards = const []}) {
  return {'name': 'Casa', 'grid_columns': 2, 'grid_rows': 2, 'cards': cards};
}

/// Arquivo com uma prancha 2 × 2 e os [cards] dados.
Uint8List _withCards(List<Object?> cards) {
  return _file(_root(boards: [_board(cards: cards)]));
}

Map<String, Object?> _card({Map<String, Object?> extra = const {}}) {
  return {
    'grid_col': 0,
    'grid_row': 0,
    'col_span': 1,
    'row_span': 1,
    'label': 'Oi',
    ...extra,
  };
}

Matcher _fails(BoardFileError kind) {
  return throwsA(
    isA<BoardFileException>().having((e) => e.kind, 'kind', kind),
  );
}

void main() {
  test('o que se exporta volta igual: textos, ids, cores, grade e links', () {
    final bytes = BoardFileCodec.encode(_boards, licenseText: _license);

    final decoded = BoardFileCodec.decode(bytes);

    expect(decoded.map((b) => b.name), ['Casa', 'Comidas']);
    expect(decoded.first.gridColumns, 4);
    expect(decoded.first.gridRows, 3);
    final water = decoded.first.cards.first;
    expect(water.placement, _boards.first.cards.first.placement);
    expect(water.content, _boards.first.cards.first.content);
    expect(water.content.symbol?.locale, 'br');
    expect(water.linkTo, 1);
    expect(decoded.first.cards.last.content, const CardContent(label: 'Oi'));
    expect(decoded.first.cards.last.linkTo, isNull);
    expect(decoded.last.cards, isEmpty);
  });

  test('o arquivo leva só as pranchas e o texto da licença', () {
    final bytes = BoardFileCodec.encode(_boards, licenseText: _license);

    final archive = ZipDecoder().decodeBytes(bytes);

    expect(archive.map((entry) => entry.name), [
      BoardFileCodec.boardsEntry,
      BoardFileCodec.licenseEntry,
    ]);
    final license = archive.last.readBytes()!;
    expect(utf8.decode(license), _license);
  });

  test('a imagem própria não vai para o arquivo', () {
    final bytes = BoardFileCodec.encode(
      const [
        NewBoard(
          name: 'Casa',
          gridColumns: 2,
          gridRows: 2,
          cards: [
            NewCard(
              placement: CardPlacement(col: 0, row: 0),
              content: CardContent(imagePath: '/privado/foto.png'),
            ),
          ],
        ),
      ],
      licenseText: _license,
    );

    final json = utf8.decode(
      ZipDecoder().decodeBytes(bytes).first.readBytes()!,
    );

    expect(json, isNot(contains('foto')));
    final read = BoardFileCodec.decode(bytes).single.cards.single;
    expect(read.content.imagePath, isNull);
  });

  test('bytes que não são um ZIP: inválido', () {
    expect(
      () => BoardFileCodec.decode(Uint8List.fromList(utf8.encode('olá'))),
      _fails(BoardFileError.invalid),
    );
  });

  test('ZIP sem a entrada das pranchas: inválido', () {
    expect(
      () => BoardFileCodec.decode(_zip({'outra.json': '{}'})),
      _fails(BoardFileError.invalid),
    );
  });

  test('outro formato ou lista vazia: inválido', () {
    expect(
      () => BoardFileCodec.decode(_file(_root(format: 'outro'))),
      _fails(BoardFileError.invalid),
    );
    expect(
      () => BoardFileCodec.decode(_file(_root(boards: const []))),
      _fails(BoardFileError.invalid),
    );
  });

  test('versão mais nova do formato: pede atualização', () {
    expect(
      () => BoardFileCodec.decode(_file(_root(version: 2))),
      _fails(BoardFileError.newerVersion),
    );
  });

  test('id de pictograma que não é só dígitos: inválido', () {
    for (final id in ['../segredo', '12a', '', '1/2']) {
      final card = _card(
        extra: {
          'symbol': {'source': 'arasaac', 'id': id},
        },
      );

      expect(
        () => BoardFileCodec.decode(_withCards([card])),
        _fails(BoardFileError.invalid),
        reason: id,
      );
    }
  });

  test('cards sobrepostos ou fora da grade: inválido', () {
    for (final cards in [
      [_card(), _card()],
      [
        _card(extra: {'grid_col': 5}),
      ],
    ]) {
      expect(
        () => BoardFileCodec.decode(_withCards(cards)),
        _fails(BoardFileError.invalid),
      );
    }
  });

  test('link para uma prancha que não está no arquivo: inválido', () {
    final card = _card(extra: {'link_board': 3});

    expect(
      () => BoardFileCodec.decode(_withCards([card])),
      _fails(BoardFileError.invalid),
    );
  });

  test('classe gramatical desconhecida vira sem classe', () {
    final card = _card(extra: {'word_class': 'inventada'});

    final decoded = BoardFileCodec.decode(_withCards([card]));

    expect(decoded.single.cards.single.content.wordClass, isNull);
  });

  test('arquivo acima do limite: grande demais', () {
    final huge = Uint8List(BoardFileCodec.maxFileBytes + 1);

    expect(() => BoardFileCodec.decode(huge), _fails(BoardFileError.tooLarge));
  });
}
