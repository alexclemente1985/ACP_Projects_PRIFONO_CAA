import 'dart:io';
import 'dart:typed_data';

import 'package:prifono_caa/app/theme/brand_tokens.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_sheet.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/presentation/card_colors.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_provider.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// A prancha pronta para o gerador de PDF e o que o rodapé precisa saber.
///
/// - [missingImages]: cards que ficaram sem a figura que deveriam ter, dos
///   quais [missingPhotos] por causa de foto própria que não está no aparelho.
/// - [hasPictogram]: algum card usa pictograma, mesmo que o download tenha
///   falhado (na dúvida, atribui).
/// - [hasPhoto]: alguma foto própria vai mesmo para o papel.
typedef AssembledSheet = ({
  BoardSheet sheet,
  int missingImages,
  int missingPhotos,
  bool hasPictogram,
  bool hasPhoto,
});

/// Transforma a prancha guardada no que vai para o papel (ADR-053).
class BoardSheetAssembler {
  BoardSheetAssembler(this.images, {required this.photos});

  /// Depois de tantas falhas de download SEGUIDAS, para de tentar: sem
  /// internet, uma prancha grande não deve esperar card por card.
  static const int maxDownloadFailures = 3;

  final SymbolImageStore images;
  final PhotoStore photos;

  Future<AssembledSheet> assemble(Board board, List<BoardCard> cards) async {
    final cells = <SheetCell>[];
    var missing = 0;
    var missingPhotos = 0;
    var failuresInARow = 0;
    var hasPictogram = false;
    var hasPhoto = false;
    for (final card in cards) {
      Uint8List? image;
      final photo = card.content.imagePath;
      final symbol = card.content.symbol;
      // A mesma regra da tela (`cardImageFile`): havendo foto, é ela, nunca as
      // duas juntas; nome que não é de foto vale como "sem foto".
      if (photo != null && PhotoStore.isValidName(photo)) {
        image = await photos.read(photo);
        if (image == null) {
          missing++;
          missingPhotos++;
        } else {
          hasPhoto = true;
        }
      } else if (symbol != null) {
        hasPictogram = true;
        try {
          final onDevice = images.isCached(symbol);
          if (onDevice || failuresInARow < maxDownloadFailures) {
            image = await _read(symbol);
            if (!onDevice) failuresInARow = 0;
          }
        } on SymbolProviderException {
          failuresInARow++;
        } on IOException {
          // Arquivo ilegível ou disco cheio: o card sai sem a figura.
        } on ArgumentError {
          // Referência que o app não conhece: o card sai sem a figura.
        }
        if (image == null) missing++;
      }
      cells.add(_cell(card, image));
    }
    return (
      sheet: BoardSheet(
        name: board.name,
        columns: board.gridColumns,
        rows: board.gridRows,
        cells: cells,
      ),
      missingImages: missing,
      missingPhotos: missingPhotos,
      hasPictogram: hasPictogram,
      hasPhoto: hasPhoto,
    );
  }

  /// Lê do aparelho; se não estiver lá, baixa antes.
  Future<Uint8List> _read(SymbolRef symbol) async {
    final file = await images.ensure(symbol);
    return file.readAsBytes();
  }

  /// O papel é sempre claro, mesmo com o app no tema escuro: card sem classe
  /// gramatical nem cor antiga sai branco com texto escuro.
  static SheetCell _cell(BoardCard card, Uint8List? image) {
    final palette = CardColors.resolve(
      wordClass: card.content.wordClass,
      legacyArgb: card.content.backgroundColor,
      themeBackground: BrandColors.branco,
      themeForeground: BrandColors.tinta,
    );
    return SheetCell(
      placement: card.placement,
      label: card.content.label,
      backgroundArgb: palette.background.toARGB32(),
      foregroundArgb: palette.foreground.toARGB32(),
      image: image,
    );
  }
}
