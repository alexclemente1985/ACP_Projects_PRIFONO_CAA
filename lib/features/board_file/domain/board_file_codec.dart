import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// Formato do arquivo `.privox` (ADR-054): um ZIP com [boardsEntry] (JSON) e
/// [licenseEntry] (texto da licença).
///
/// Leva só textos e identificações de pictogramas: nunca imagens, PIN ou
/// ajustes. Os nomes dos campos são parte do formato: NUNCA mude um nome já
/// publicado; campo novo exige pensar nos arquivos antigos.
abstract final class BoardFileCodec {
  static const String format = 'privox.boards';
  static const int version = 1;
  static const String boardsEntry = 'pranchas.json';
  static const String licenseEntry = 'LICENCA.txt';

  /// Limites contra arquivos absurdos. Quem exporta respeita os mesmos, para
  /// nunca gerar um arquivo que não volta.
  static const int maxFileBytes = 5 * 1024 * 1024;
  static const int maxJsonBytes = 20 * 1024 * 1024;
  static const int maxBoards = 500;

  static final RegExp _symbolId = RegExp(r'^[0-9]{1,12}$');
  static final RegExp _symbolLocale = RegExp(r'^[A-Za-z_-]{2,10}$');

  static Uint8List encode(
    List<NewBoard> boards, {
    required String licenseText,
  }) {
    if (boards.length > maxBoards) _tooLarge();
    final json = utf8.encode(
      jsonEncode({
        'format': format,
        'version': version,
        'boards': [for (final board in boards) _boardToJson(board)],
      }),
    );
    if (json.length > maxJsonBytes) _tooLarge();
    final license = utf8.encode(licenseText);
    final archive = Archive()
      ..addFile(ArchiveFile(boardsEntry, json.length, json))
      ..addFile(ArchiveFile(licenseEntry, license.length, license));
    final bytes = Uint8List.fromList(ZipEncoder().encode(archive));
    if (bytes.length > maxFileBytes) _tooLarge();
    return bytes;
  }

  /// Lê um arquivo que veio de fora: nada é presumido. Lança
  /// [BoardFileException].
  static List<NewBoard> decode(Uint8List bytes) {
    if (bytes.length > maxFileBytes) _tooLarge();
    final root = _map(_readJson(bytes));
    if (root['format'] != format) _invalid();
    final fileVersion = _int(root, 'version');
    if (fileVersion < 1) _invalid();
    if (fileVersion > version) {
      throw const BoardFileException(BoardFileError.newerVersion);
    }
    final items = _list(root, 'boards');
    if (items.isEmpty) _invalid();
    if (items.length > maxBoards) _tooLarge();
    final boards = [for (final item in items) _board(item)];
    try {
      checkNewBoards(boards);
    } on ArgumentError {
      _invalid(); // nome vazio, grade, posição ou link impossíveis
    }
    return boards;
  }

  /// Abre o ZIP e lê SÓ a entrada conhecida, na memória (nada é extraído para
  /// o disco).
  static Object? _readJson(Uint8List bytes) {
    try {
      for (final entry in ZipDecoder().decodeBytes(bytes)) {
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
      // Conteúdo de fora: qualquer falha de leitura é "arquivo inválido".
      _invalid();
    }
  }

  static Map<String, Object?> _boardToJson(NewBoard board) {
    return {
      'name': board.name,
      'grid_columns': board.gridColumns,
      'grid_rows': board.gridRows,
      'cards': [for (final card in board.cards) _cardToJson(card)],
    };
  }

  static Map<String, Object?> _cardToJson(NewCard card) {
    final content = card.content;
    final symbol = content.symbol;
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
      'word_class': ?content.wordClass?.key,
      'background_color': ?content.backgroundColor,
      'link_board': ?card.linkTo,
    };
  }

  static NewBoard _board(Object? item) {
    final map = _map(item);
    return NewBoard(
      name: _string(map, 'name'),
      gridColumns: _int(map, 'grid_columns'),
      gridRows: _int(map, 'grid_rows'),
      cards: [for (final card in _list(map, 'cards')) _card(card)],
    );
  }

  static NewCard _card(Object? item) {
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
        backgroundColor: _optionalInt(map, 'background_color'),
        wordClass: WordClass.fromKey(_optionalString(map, 'word_class')),
      ),
    );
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
