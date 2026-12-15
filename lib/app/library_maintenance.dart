import 'package:flutter/foundation.dart';
import 'package:prifono_caa/features/board_file/data/symbol_downloader.dart';
import 'package:prifono_caa/features/boards/domain/board_repository.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// O que a arrumação fez.
typedef MaintenanceReport = ({int removedPhotos, int missingSymbols});

/// Arrumação das imagens, uma vez a cada abertura do app (ADR-061):
/// 1. apaga fotos que nenhum card usa;
/// 2. baixa pictogramas que faltam (a cópia de segurança do Android não os
///    leva, então depois de uma restauração eles precisam voltar).
class LibraryMaintenance {
  LibraryMaintenance({
    required this.boards,
    required this.symbols,
    required this.photos,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Folga para o relógio dos arquivos, que pode ser menos preciso.
  static const Duration grace = Duration(minutes: 1);

  final BoardRepository boards;
  final SymbolImageStore symbols;
  final PhotoStore photos;
  final DateTime Function() _clock;

  /// Nunca lança. `null` = não deu para arrumar; tenta na próxima abertura.
  Future<MaintenanceReport?> run() async {
    // Marcado antes de ler o banco: o que for criado daqui em diante fica.
    final cutoff = _clock().subtract(grace);
    try {
      final usedPhotos = <String>{};
      final usedSymbols = <SymbolRef>{};
      // Se a leitura falhar, nada é apagado.
      // Todos os perfis: foto de outro perfil continua em uso.
      for (final board in await boards.listAllBoards()) {
        for (final card in await boards.listCards(board.id)) {
          final photo = card.content.imagePath;
          if (photo != null) usedPhotos.add(photo);
          final symbol = card.content.symbol;
          if (symbol != null) usedSymbols.add(symbol);
        }
      }
      final removed = await photos.removeUnused(usedPhotos, olderThan: cutoff);
      final missing = await SymbolDownloader(symbols).download(usedSymbols);
      return (removedPhotos: removed, missingSymbols: missing);
    } on Exception catch (error) {
      debugPrint('Falha na arrumação das imagens: $error');
      return null;
    }
  }
}
