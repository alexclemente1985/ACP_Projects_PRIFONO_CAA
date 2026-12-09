import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/photos/domain/photo_name.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// O que se lê de um arquivo `.privox`: as pranchas e as fotos que elas usam.
///
/// Em cada card, `imagePath` é o NOME DA FOTO DENTRO DO ARQUIVO, chave de
/// [photos]; quem importa grava cada foto no aparelho com um nome novo e
/// troca o `imagePath` antes de salvar a prancha.
class BoardFileData {
  const BoardFileData({required this.boards, this.photos = const {}});

  final List<NewBoard> boards;
  final Map<String, Uint8List> photos;
}

/// Formato do arquivo `.privox` (ADR-054, ADR-065): um ZIP com [boardsEntry]
/// (JSON), [licenseEntry] (texto da licença) e, na versão 2, as fotos dos
/// cards em `fotos/<nome>.jpg`.
///
/// Versão 1: só textos e identificações de pictogramas. Versão 2: igual, mais
/// o campo `photo` nos cards e as fotos; o arquivo só é versão 2 quando leva
/// ao menos uma foto, para o aplicativo mais antigo continuar lendo o que não
/// tem foto. Nunca leva PIN nem ajustes. Os nomes dos campos são parte do
/// formato: NUNCA mude um nome já publicado; campo novo exige pensar nos
/// arquivos antigos.
abstract final class BoardFileCodec {
  static const String format = 'privox.boards';

  /// Sem fotos.
  static const int baseVersion = 1;

  /// Com fotos.
  static const int photosVersion = 2;

  /// A maior versão que este aplicativo lê.
  static const int version = photosVersion;

  static const String boardsEntry = 'pranchas.json';
  static const String licenseEntry = 'LICENCA.txt';
  static const String photosFolder = 'fotos/';

  /// Limites contra arquivos absurdos. Quem exporta respeita os mesmos, para
  /// nunca gerar um arquivo que não volta.
  static const int maxFileBytes = 5 * 1024 * 1024;

  /// Arquivo com fotos (versão 2).
  static const int maxFileBytesWithPhotos = 40 * 1024 * 1024;
  static const int maxPhotoBytes = 1024 * 1024;
  static const int maxJsonBytes = 20 * 1024 * 1024;
  static const int maxBoards = 500;

  static final RegExp _symbolId = RegExp(r'^[0-9]{1,12}$');
  static final RegExp _symbolLocale = RegExp(r'^[A-Za-z_-]{2,10}$');

  /// Gera o arquivo. [photos] são as fotos disponíveis, por nome (o
  /// `imagePath` dos cards): só vão as usadas por algum card e que sejam
  /// JPEG; o `imagePath` de card sem foto disponível é descartado. Com ao
  /// menos uma foto no arquivo, ele é versão 2. Lança [BoardFileException]
  /// ([BoardFileError.tooLarge]) se passar dos limites.
  static Uint8List encode(
    List<NewBoard> boards, {
    required String licenseText,
    Map<String, Uint8List> photos = const {},
  }) {
    if (boards.length > maxBoards) _tooLarge();
    final used = <String, Uint8List>{};
    for (final board in boards) {
      for (final card in board.cards) {
        final name = card.content.imagePath;
        final jpeg = name == null ? null : photos[name];
        if (name == null || jpeg == null) continue;
        if (!PhotoName.isValid(name) || !_looksLikeJpeg(jpeg)) continue;
        if (jpeg.length > maxPhotoBytes) _tooLarge();
        used[name] = jpeg;
      }
    }
    final hasPhotos = used.isNotEmpty;
    final usedNames = used.keys.toSet();

    final json = utf8.encode(
      jsonEncode({
        'format': format,
        'version': hasPhotos ? photosVersion : baseVersion,
        'boards': [
          for (final board in boards) _boardToJson(board, usedNames),
        ],
      }),
    );
    if (json.length > maxJsonBytes) _tooLarge();
    final license = utf8.encode(licenseText);
    final archive = Archive()
      ..addFile(ArchiveFile(boardsEntry, json.length, json))
      ..addFile(ArchiveFile(licenseEntry, license.length, license));
    for (final name in used.keys.toList()..sort()) {
      final jpeg = used[name]!;
      archive.addFile(ArchiveFile('$photosFolder$name', jpeg.length, jpeg));
    }
    final bytes = Uint8List.fromList(ZipEncoder().encode(archive));
    if (bytes.length > (hasPhotos ? maxFileBytesWithPhotos : maxFileBytes)) {
      _tooLarge();
    }
    return bytes;
  }

  /// Lê só as pranchas, SEM fotos (`imagePath` sempre `null`). Lança
  /// [BoardFileException].
  static List<NewBoard> decode(Uint8List bytes) {
    return _decode(bytes, withPhotos: false).boards;
  }

  /// Lê as pranchas e as fotos. Card cuja foto falta ou não é JPEG fica sem
  /// imagem. Lança [BoardFileException].
  static BoardFileData decodeFile(Uint8List bytes) {
    return _decode(bytes, withPhotos: true);
  }

  /// Lê um arquivo que veio de fora: nada é presumido.
  static BoardFileData _decode(Uint8List bytes, {required bool withPhotos}) {
    if (bytes.length > maxFileBytesWithPhotos) _tooLarge();
    final archive = _openArchive(bytes);
    final root = _map(_readJson(archive));
    if (root['format'] != format) _invalid();
    final fileVersion = _int(root, 'version');
    if (fileVersion < baseVersion) _invalid();
    if (fileVersion > version) {
      throw const BoardFileException(BoardFileError.newerVersion);
    }
    // Sem fotos, o arquivo é pequeno; só a versão 2 pode passar de 5 MB.
    if (fileVersion < photosVersion && bytes.length > maxFileBytes) {
      _tooLarge();
    }
    final items = _list(root, 'boards');
    if (items.isEmpty) _invalid();
    if (items.length > maxBoards) _tooLarge();
    final readPhotos = withPhotos && fileVersion >= photosVersion;
    var boards = [
      for (final item in items) _board(item, readPhotos: readPhotos),
    ];
    try {
      checkNewBoards(boards);
    } on ArgumentError {
      _invalid(); // nome vazio, grade, posição ou link impossíveis
    }
    if (!readPhotos) return BoardFileData(boards: boards);

    final photos = _readPhotos(archive, _photoNames(boards));
    boards = [for (final board in boards) _keepPhotos(board, photos.keys)];
    return BoardFileData(boards: boards, photos: photos);
  }

  static Archive _openArchive(Uint8List bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes);
    } on Object catch (_) {
      // Conteúdo de fora: qualquer falha de leitura é "arquivo inválido".
      _invalid();
    }
  }

  /// Lê SÓ a entrada conhecida, na memória (nada é extraído para o disco).
  static Object? _readJson(Archive archive) {
    try {
      for (final entry in archive) {
        if (!entry.isFile || entry.name != boardsEntry) continue;
        if (entry.size > maxJsonBytes) _tooLarge();
        final content = entry.readBytes();
        if (content == null || content.length > maxJsonBytes) _invalid();
        return jsonDecode(utf8.decode(content));
      }
      _invalid();
    } on BoardFileException {
      rethrow;
    } on Object catch (_) {
      _invalid();
    }
  }

  /// As fotos pedidas, só as entradas `fotos/<nome válido>`: o resto do ZIP é
  /// ignorado. Foto que não é JPEG é descartada (o card fica sem imagem); foto
  /// acima do limite, ou fotos que somam mais que o limite do arquivo, tornam
  /// o arquivo grande demais.
  static Map<String, Uint8List> _readPhotos(
    Archive archive,
    Set<String> wanted,
  ) {
    final photos = <String, Uint8List>{};
    if (wanted.isEmpty) return photos;
    var total = 0;
    try {
      for (final entry in archive) {
        if (!entry.isFile || !entry.name.startsWith(photosFolder)) continue;
        final name = entry.name.substring(photosFolder.length);
        if (!wanted.contains(name) || photos.containsKey(name)) continue;
        if (entry.size > maxPhotoBytes) _tooLarge();
        final content = entry.readBytes();
        if (content == null || content.length > maxPhotoBytes) _tooLarge();
        total += content.length;
        if (total > maxFileBytesWithPhotos) _tooLarge();
        if (_looksLikeJpeg(content)) photos[name] = content;
      }
    } on BoardFileException {
      rethrow;
    } on Object catch (_) {
      _invalid();
    }
    return photos;
  }

  /// JPEG começa por FF D8 FF. Não prova que a imagem abre, mas barra o que
  /// claramente não é uma foto.
  static bool _looksLikeJpeg(Uint8List bytes) {
    return bytes.length > 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;
  }

  static Set<String> _photoNames(List<NewBoard> boards) {
    return {
      for (final board in boards)
        for (final card in board.cards) ?card.content.imagePath,
    };
  }

  /// A prancha com o `imagePath` só nos cards cuja foto chegou.
  static NewBoard _keepPhotos(NewBoard board, Iterable<String> available) {
    final names = available.toSet();
    return NewBoard(
      name: board.name,
      gridColumns: board.gridColumns,
      gridRows: board.gridRows,
      cards: [
        for (final card in board.cards)
          names.contains(card.content.imagePath)
              ? card
              : NewCard(
                  placement: card.placement,
                  linkTo: card.linkTo,
                  content: CardContent(
                    label: card.content.label,
                    speechText: card.content.speechText,
                    symbol: card.content.symbol,
                    backgroundColor: card.content.backgroundColor,
                    wordClass: card.content.wordClass,
                  ),
                ),
      ],
    );
  }

  static Map<String, Object?> _boardToJson(
    NewBoard board,
    Set<String> photos,
  ) {
    return {
      'name': board.name,
      'grid_columns': board.gridColumns,
      'grid_rows': board.gridRows,
      'cards': [for (final card in board.cards) _cardToJson(card, photos)],
    };
  }

  static Map<String, Object?> _cardToJson(NewCard card, Set<String> photos) {
    final content = card.content;
    final symbol = content.symbol;
    final photo = content.imagePath;
    return {
      'grid_col': card.placement.col,
      'grid_row': card.placement.row,
      'col_span': card.placement.colSpan,
      'row_span': card.placement.rowSpan,
      'label': content.label,
      'speech_text': ?content.speechText,
      if (symbol != null)
        'symbol': {
          'source': symbol.source,
          'id': symbol.id,
          'locale': ?symbol.locale,
        },
      if (photo != null && photos.contains(photo)) 'photo': photo,
      'word_class': ?content.wordClass?.key,
      'background_color': ?content.backgroundColor,
      'link_board': ?card.linkTo,
    };
  }

  static NewBoard _board(Object? item, {required bool readPhotos}) {
    final map = _map(item);
    return NewBoard(
      name: _string(map, 'name'),
      gridColumns: _int(map, 'grid_columns'),
      gridRows: _int(map, 'grid_rows'),
      cards: [
        for (final card in _list(map, 'cards'))
          _card(card, readPhotos: readPhotos),
      ],
    );
  }

  static NewCard _card(Object? item, {required bool readPhotos}) {
    final map = _map(item);
    final symbol = map['symbol'];
    return NewCard(
      placement: CardPlacement(
        col: _int(map, 'grid_col'),
        row: _int(map, 'grid_row'),
        colSpan: _int(map, 'col_span'),
        rowSpan: _int(map, 'row_span'),
      ),
      linkTo: _optionalInt(map, 'link_board'),
      content: CardContent(
        label: _optionalString(map, 'label') ?? '',
        speechText: _optionalString(map, 'speech_text'),
        symbol: symbol == null ? null : _symbol(symbol),
        imagePath: readPhotos ? _photo(map) : null,
        backgroundColor: _optionalInt(map, 'background_color'),
        wordClass: WordClass.fromKey(_optionalString(map, 'word_class')),
      ),
    );
  }

  /// O nome vira só uma chave do ZIP, mas só nomes no formato do app passam.
  static String? _photo(Map<String, Object?> map) {
    final name = _optionalString(map, 'photo');
    if (name == null) return null;
    if (!PhotoName.isValid(name)) _invalid();
    return name;
  }

  /// O id vira nome de arquivo e endereço de imagem: só dígitos passam.
  static SymbolRef _symbol(Object item) {
    final map = _map(item);
    final source = _string(map, 'source');
    final id = _string(map, 'id');
    final locale = _optionalString(map, 'locale');
    if (source != SymbolRef.arasaac ||
        !_symbolId.hasMatch(id) ||
        (locale != null && !_symbolLocale.hasMatch(locale))) {
      _invalid();
    }
    return SymbolRef(source: source, id: id, locale: locale);
  }

  static Map<String, Object?> _map(Object? value) {
    if (value is Map<String, Object?>) return value;
    _invalid();
  }

  static List<Object?> _list(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is List<Object?>) return value;
    _invalid();
  }

  static String _string(Map<String, Object?> map, String key) {
    return _optionalString(map, key) ?? _invalid();
  }

  static String? _optionalString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is String?) return value;
    _invalid();
  }

  static int _int(Map<String, Object?> map, String key) {
    return _optionalInt(map, key) ?? _invalid();
  }

  static int? _optionalInt(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is int?) return value;
    _invalid();
  }

  static Never _invalid() {
    throw const BoardFileException(BoardFileError.invalid);
  }

  static Never _tooLarge() {
    throw const BoardFileException(BoardFileError.tooLarge);
  }
}
