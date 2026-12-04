import 'dart:typed_data';

/// Por que um arquivo de pranchas não pôde ser lido ou gerado.
enum BoardFileError { invalid, tooLarge, newerVersion }

class BoardFileException implements Exception {
  const BoardFileException(this.kind);

  final BoardFileError kind;

  @override
  String toString() => 'BoardFileException($kind)';
}

/// Janelas de salvar e de abrir arquivo do sistema (ADR-054). O destino pode
/// ser o aparelho ou um serviço de nuvem do usuário: quem decide é ele.
abstract interface class BoardFileIo {
  /// Pede onde salvar. `false` = a pessoa desistiu.
  Future<bool> save({required Uint8List bytes, required String fileName});

  /// Pede um arquivo. `null` = a pessoa desistiu. Lança [BoardFileException]
  /// se o arquivo for grande demais.
  Future<Uint8List?> pick();
}
