import 'dart:convert';
import 'dart:math';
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

  test('sem a foto em mãos, o imagePath não vai para o arquivo', () {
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
      () => BoardFileCodec.decode(_file(_root(version: 3))),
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
    final huge = Uint8List(BoardFileCodec.maxFileBytesWithPhotos + 1);

    expect(() => BoardFileCodec.decode(huge), _fails(BoardFileError.tooLarge));
  });

  test('arquivo versão 1 acima de 5 MB: grande demais', () {
    final random = Random(1);
    final noise = Uint8List.fromList([
      for (var i = 0; i < BoardFileCodec.maxFileBytes + 1; i++)
        random.nextInt(256),
    ]);
    final archive = Archive();
    final json = utf8.encode(jsonEncode(_root()));
    archive
      ..addFile(ArchiveFile(BoardFileCodec.boardsEntry, json.length, json))
      ..addFile(ArchiveFile('enchimento.bin', noise.length, noise));
    final bytes = Uint8List.fromList(ZipEncoder().encode(archive));
    expect(bytes.length, greaterThan(BoardFileCodec.maxFileBytes));

    expect(() => BoardFileCodec.decode(bytes), _fails(BoardFileError.tooLarge));
  });

  group('fotos (versão 2, ADR-065)', () {
    final jpegA = _jpeg(1);
    final jpegB = _jpeg(2);
    final nameA = 'a' * 32 + '.jpg';
    final nameB = 'b' * 32 + '.jpg';

    NewBoard board(List<String?> photos) {
      return NewBoard(
        name: 'Casa',
        gridColumns: 4,
        gridRows: 4,
        cards: [
          for (var i = 0; i < photos.length; i++)
            NewCard(
              placement: CardPlacement(col: i, row: 0),
              content: CardContent(label: 'C$i', imagePath: photos[i]),
            ),
        ],
      );
    }

    List<String> entries(Uint8List bytes) {
      return [for (final file in ZipDecoder().decodeBytes(bytes)) file.name];
    }

    int versionOf(Uint8List bytes) {
      final entry = ZipDecoder().decodeBytes(bytes).findFile(
        BoardFileCodec.boardsEntry,
      )!;
      final json = jsonDecode(utf8.decode(entry.readBytes()!));
      return (json as Map<String, Object?>)['version']! as int;
    }

    test('sem fotos o arquivo continua versão 1', () {
      final bytes = BoardFileCodec.encode(
        [board([null])],
        licenseText: _license,
        photos: {nameA: jpegA},
      );

      expect(versionOf(bytes), 1);
      expect(entries(bytes), [
        BoardFileCodec.boardsEntry,
        BoardFileCodec.licenseEntry,
      ]);
    });

    test('com foto: versão 2, foto em fotos/ e card só com o nome', () {
      final bytes = BoardFileCodec.encode(
        [board([nameA, null, nameB])],
        licenseText: _license,
        photos: {nameA: jpegA, nameB: jpegB},
      );

      expect(versionOf(bytes), 2);
      expect(entries(bytes), containsAll(['fotos/$nameA', 'fotos/$nameB']));
      final json = utf8.decode(
        ZipDecoder().decodeBytes(bytes).findFile('pranchas.json')!.readBytes()!,
      );
      expect(json, contains('"photo":"$nameA"'));
      expect(json, isNot(contains('fotos/')));
    });

    test('ida e volta: pranchas e fotos iguais', () {
      final bytes = BoardFileCodec.encode(
        [board([nameA, nameB])],
        licenseText: _license,
        photos: {nameA: jpegA, nameB: jpegB},
      );

      final file = BoardFileCodec.decodeFile(bytes);

      expect(
        file.boards.single.cards.map((c) => c.content.imagePath),
        [nameA, nameB],
      );
      expect(file.photos, {nameA: jpegA, nameB: jpegB});
    });

    test('foto usada por dois cards entra uma vez só', () {
      final bytes = BoardFileCodec.encode(
        [board([nameA, nameA])],
        licenseText: _license,
        photos: {nameA: jpegA, nameB: jpegB},
      );

      expect(entries(bytes).where((n) => n.startsWith('fotos/')), [
        'fotos/$nameA',
      ]);
    });

    test('sem os bytes, ou sem ser JPEG, ou com nome fora do padrão: sem foto', () {
      final bytes = BoardFileCodec.encode(
        [board([nameA, nameB, '/privado/foto.jpg'])],
        licenseText: _license,
        photos: {
          nameB: Uint8List.fromList([1, 2, 3, 4, 5]),
          '/privado/foto.jpg': jpegA,
        },
      );

      expect(versionOf(bytes), 1);
      expect(
        BoardFileCodec.decodeFile(bytes).boards.single.cards.map(
          (c) => c.content.imagePath,
        ),
        everyElement(isNull),
      );
    });

    test('decode (sem fotos) lê um arquivo com fotos e deixa o imagePath nulo', () {
      final bytes = BoardFileCodec.encode(
        [board([nameA])],
        licenseText: _license,
        photos: {nameA: jpegA},
      );

      expect(BoardFileCodec.decode(bytes).single.cards.single.content.imagePath, isNull);
    });

    test('foto de mais de 1 MB: grande demais, ao gerar e ao ler', () {
      final big = Uint8List(BoardFileCodec.maxPhotoBytes + 1)
        ..setRange(0, 3, [0xFF, 0xD8, 0xFF]);

      expect(
        () => BoardFileCodec.encode(
          [board([nameA])],
          licenseText: _license,
          photos: {nameA: big},
        ),
        _fails(BoardFileError.tooLarge),
      );
      final forged = _fileWithPhotos(
        [nameA],
        {'fotos/$nameA': big},
      );
      expect(
        () => BoardFileCodec.decodeFile(forged),
        _fails(BoardFileError.tooLarge),
      );
    });

    test('nome de foto fora do padrão no JSON: inválido', () {
      for (final name in [
        '../fora.jpg',
        'fotos/$nameA',
        'A' * 32 + '.jpg',
        'a' * 32 + '.png',
        'a' * 31 + '.jpg',
        '',
      ]) {
        expect(
          () => BoardFileCodec.decodeFile(_fileWithPhotos([name], const {})),
          _fails(BoardFileError.invalid),
          reason: name,
        );
      }
    });

    test('foto citada e ausente do ZIP: o card fica sem imagem', () {
      final bytes = _fileWithPhotos([nameA, nameB], {'fotos/$nameB': jpegB});

      final file = BoardFileCodec.decodeFile(bytes);

      expect(
        file.boards.single.cards.map((c) => c.content.imagePath),
        [null, nameB],
      );
      expect(file.photos.keys, [nameB]);
    });

    test('foto que não é JPEG é descartada', () {
      final bytes = _fileWithPhotos(
        [nameA],
        {'fotos/$nameA': Uint8List.fromList(utf8.encode('<html>oi</html>'))},
      );

      final file = BoardFileCodec.decodeFile(bytes);

      expect(file.photos, isEmpty);
      expect(file.boards.single.cards.single.content.imagePath, isNull);
    });

    test('entradas que ninguém cita, ou fora de fotos/, são ignoradas', () {
      final bytes = _fileWithPhotos(
        [nameA],
        {
          'fotos/$nameA': jpegA,
          'fotos/$nameB': jpegB,
          nameB: jpegB,
          'outra/$nameB': jpegB,
        },
      );

      expect(BoardFileCodec.decodeFile(bytes).photos, {nameA: jpegA});
    });

    test('versão 1 que cita foto: o campo é ignorado', () {
      final card = _card(extra: {'photo': nameA});
      final bytes = _zipBytes({
        BoardFileCodec.boardsEntry: utf8.encode(
          jsonEncode(_root(boards: [_board(cards: [card])])),
        ),
        'fotos/$nameA': jpegA,
      });

      final file = BoardFileCodec.decodeFile(bytes);

      expect(file.photos, isEmpty);
      expect(file.boards.single.cards.single.content.imagePath, isNull);
    });
  });
}

Uint8List _jpeg(int seed) {
  return Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, seed, seed, seed]);
}

Uint8List _zipBytes(Map<String, List<int>> entries) {
  final archive = Archive();
  for (final MapEntry(key: name, value: data) in entries.entries) {
    archive.addFile(ArchiveFile(name, data.length, data));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

/// Arquivo versão 2 com um card por nome de [photoNames] e as [entries] dadas
/// (além do `pranchas.json`).
Uint8List _fileWithPhotos(
  List<String> photoNames,
  Map<String, Uint8List> entries,
) {
  final cards = [
    for (var i = 0; i < photoNames.length; i++)
      _card(extra: {'grid_col': i, 'photo': photoNames[i]}),
  ];
  final json = jsonEncode({
    'format': BoardFileCodec.format,
    'version': 2,
    'boards': [
      {'name': 'Casa', 'grid_columns': 4, 'grid_rows': 2, 'cards': cards},
    ],
  });
  return _zipBytes({
    BoardFileCodec.boardsEntry: utf8.encode(json),
    ...entries,
  });
}
