import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/board_file/domain/full_backup_codec.dart';

/// As janelas de salvar e abrir do sistema, pelo `file_picker` (ADR-054).
class SystemBoardFileIo implements BoardFileIo {
  const SystemBoardFileIo();

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final saved = await FilePicker.saveFile(fileName: fileName, bytes: bytes);
    return saved != null;
  }

  /// Qualquer tipo de arquivo é oferecido: o Android não conhece a extensão
  /// `.privox`, e quem decide se o arquivo serve é a leitura do conteúdo.
  @override
  Future<Uint8List?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    final length = file.lengthSync() ?? await file.length();
    // O maior arquivo que o app lê é o backup geral (ADR-074).
    if (length != null && length > FullBackupCodec.maxFileBytes) {
      throw const BoardFileException(BoardFileError.tooLarge);
    }
    return file.readAsBytes();
  }
}
