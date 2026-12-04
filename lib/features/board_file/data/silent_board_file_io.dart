import 'dart:typed_data';

import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';

/// Não abre janela nenhuma: padrão do `AppScope`, para os testes que não
/// tratam de arquivo.
class SilentBoardFileIo implements BoardFileIo {
  const SilentBoardFileIo();

  @override
  Future<bool> save({
    required Uint8List bytes,
    required String fileName,
  }) async {
    return false;
  }

  @override
  Future<Uint8List?> pick() async => null;
}
