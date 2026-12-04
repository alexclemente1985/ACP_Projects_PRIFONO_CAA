import 'dart:io';

import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_provider.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// Garante no aparelho as imagens dos pictogramas de um arquivo importado
/// (ADR-054): a tela da prancha só lê o que já está guardado.
class SymbolDownloader {
  SymbolDownloader(this.images);

  /// Depois de tantas falhas SEGUIDAS, para de tentar: sem internet, um
  /// arquivo grande não deve esperar pictograma por pictograma.
  static const int maxFailuresInARow = 3;

  final SymbolImageStore images;

  /// Devolve quantos pictogramas continuam faltando.
  Future<int> download(Iterable<SymbolRef> symbols) async {
    var missing = 0;
    var failuresInARow = 0;
    for (final symbol in symbols.toSet()) {
      try {
        if (images.isCached(symbol)) continue;
        if (failuresInARow >= maxFailuresInARow) {
          missing++;
          continue;
        }
        await images.ensure(symbol);
        failuresInARow = 0;
      } on SymbolProviderException {
        failuresInARow++;
        missing++;
      } on IOException {
        missing++; // disco cheio, por exemplo
      } on ArgumentError {
        missing++; // referência que o app não conhece
      }
    }
    return missing;
  }
}
