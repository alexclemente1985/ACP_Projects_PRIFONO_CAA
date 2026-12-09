import 'dart:io';

import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_provider.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// Arquivo da imagem de um card, para a prancha e para a barra de frase
/// (ADR-064): a foto própria, se houver, senão o pictograma; `null` sem
/// imagem.
///
/// Só devolve o caminho: o arquivo pode ainda não existir (pictograma por
/// baixar, foto apagada); quem desenha trata o erro de leitura.
File? cardImageFile(
  AppScope scope, {
  required String? imagePath,
  required SymbolRef? symbol,
}) {
  // Nome que não é de foto (arquivo importado, banco antigo) vale como "sem
  // foto": `PhotoStore.fileFor` lançaria.
  if (imagePath != null && PhotoStore.isValidName(imagePath)) {
    return scope.photos.fileFor(imagePath);
  }
  if (symbol == null) return null;
  return scope.symbolImages.fileFor(symbol, size: SymbolImageSize.medium);
}
