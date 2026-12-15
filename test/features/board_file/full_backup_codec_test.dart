import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/board_file/domain/full_backup_codec.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';

// O ARQUIVO DO BACKUP GERAL (ADR-074).

const _photo = '11111111111111111111111111111111.jpg';
final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

const _home = NewBoard(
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

const _food = NewBoard(
  name: 'Comidas',
  gridColumns: 2,
  gridRows: 2,
  cards: [
    NewCard(
      placement: CardPlacement(col: 0, row: 0),
      content: CardContent(label: 'Pão', imagePath: _photo),
    ),
  ],
);

const _profiles = [
  NewProfile(name: '', boards: [_home, _food]),
  NewProfile(name: 'Ana', boards: [_food]),
  NewProfile(name: 'Bia'),
];

Uint8List _encode([
  List<NewProfile> profiles = _profiles,
  Map<String, Uint8List> photos = const {},
]) {
  return FullBackupCodec.encode(
    profiles,
    licenseText: 'licença',
    photos: photos,
  );
}

Matcher _fails(BoardFileError kind) => throwsA(
      isA<BoardFileException>().having((e) => e.kind, 'kind', kind),
    );

/// Um backup montado à mão, com a lista de perfis [profiles].
Uint8List _forged(Object? profiles, {Map<String, List<int>> files = const {}}) {
  final manifest = utf8.encode(
    jsonEncode({
      'format': BoardFileCodec.format,
      'version': FullBackupCodec.version,
      'profiles': profiles,
    }),
  );
  final archive = Archive()
    ..addFile(
      ArchiveFile(BoardFileCodec.boardsEntry, manifest.length, manifest),
    );
  for (final MapEntry(key: name, value: bytes) in files.entries) {
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  test('leva os perfis, as pranchas, os links e as fotos', () {
    final read = FullBackupCodec.tryDecode(
      _encode(_profiles, {_photo: _jpeg}),
    )!;

    expect([for (final p in read) p.profile.name], ['', 'Ana', 'Bia']);
    expect(
      [for (final b in read.first.profile.boards) b.name],
      ['Casa', 'Comidas'],
    );
    expect(read.first.profile.boards.first.cards.single.linkTo, 1);
    expect(read.first.photos, {_photo: _jpeg});
    expect(read[1].photos, {_photo: _jpeg});
    expect(read[2].profile.boards, isEmpty);
  });

  test('sem as fotos, o card vai sem imagem', () {
    final read = FullBackupCodec.tryDecode(_encode())!;

    expect(read[1].photos, isEmpty);
    expect(
      read[1].profile.boards.single.cards.single.content.imagePath,
      isNull,
    );
  });

  test('o app anterior responde "atualize", e não "arquivo inválido"', () {
    expect(
      () => BoardFileCodec.decodeFile(_encode()),
      _fails(BoardFileError.newerVersion),
    );
  });

  test('arquivo de pranchas comum ou lixo não é backup', () {
    final boards = BoardFileCodec.encode([_food], licenseText: 'x');

    expect(FullBackupCodec.tryDecode(boards), isNull);
    expect(
      FullBackupCodec.tryDecode(Uint8List.fromList([1, 2, 3])),
      isNull,
    );
  });

  test('perfis demais não são gravados nem lidos', () {
    final many = [
      for (var i = 0; i <= FullBackupCodec.maxProfiles; i++)
        NewProfile(name: 'P$i'),
    ];

    expect(() => _encode(many), _fails(BoardFileError.tooLarge));
    expect(
      () => FullBackupCodec.tryDecode(
        _forged([
          for (final p in many) {'name': p.name},
        ]),
      ),
      _fails(BoardFileError.tooLarge),
    );
  });

  test('lista de perfis com defeito é recusada', () {
    final inner = BoardFileCodec.encode([_food], licenseText: 'x');
    const one = 'perfis/1.privox';
    final broken = <Uint8List>[
      _forged(const <Object>[]),
      _forged('nada'),
      _forged([
        {'name': 1},
      ]),
      _forged([
        {'name': 'A', 'file': one}, // o arquivo não está lá
      ]),
      _forged(
        [
          {'name': 'A', 'file': '../fora.privox'},
        ],
        files: {'../fora.privox': inner},
      ),
      _forged(
        [
          {'name': 'A', 'file': one},
          {'name': 'B', 'file': one}, // repetido
        ],
        files: {one: inner},
      ),
    ];

    for (final bytes in broken) {
      expect(
        () => FullBackupCodec.tryDecode(bytes),
        _fails(BoardFileError.invalid),
      );
    }
  });

  test('nome comprido demais é encurtado', () {
    final read = FullBackupCodec.tryDecode(
      _forged([
        {'name': '  ${'a' * 90}  '},
      ]),
    )!;

    expect(read.single.profile.name, 'a' * 40);
  });

  test('o nome do arquivo leva a data', () {
    expect(
      backupFileName(DateTime(2026, 12, 4)),
      'privox-backup-2026-12-04.privox',
    );
  });
}
