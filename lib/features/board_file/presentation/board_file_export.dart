import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_file/domain/board_collector.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';

/// Salva num arquivo `.privox` a prancha [board] (com as que ela alcança por
/// link) ou, sem [board], todas (ADR-054).
///
/// Se algum card tem foto própria, pergunta se as fotos vão junto (ADR-065).
/// [onPrepared] é chamado antes de a janela do sistema abrir. Se a edição
/// travar durante o preparo, nada é aberto.
Future<void> exportBoardFile(
  BuildContext context, {
  required VoidCallback onPrepared,
  Board? board,
}) async {
  // Capturados ANTES dos awaits.
  final scope = AppScope.of(context);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  void say(String text) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  try {
    final boards = await collectBoards(scope.boards, rootId: board?.id);
    if (boards.isEmpty) {
      say(l10n.boardFileNothingToExport);
      return;
    }

    // As fotos que existem de fato no aparelho; card cuja foto sumiu vai sem.
    final photos = <String, Uint8List>{};
    for (final name in photoNamesOf(boards)) {
      final bytes = await scope.photos.read(name);
      if (bytes != null) photos[name] = bytes;
    }

    var withPhotos = false;
    if (photos.isNotEmpty) {
      if (!context.mounted) return;
      final choice = await _askPhotos(context, count: photos.length);
      if (choice == null) return; // Cancelar
      withPhotos = choice;
    }

    Uint8List encode({required bool includePhotos}) {
      return BoardFileCodec.encode(
        boards,
        licenseText: boardFileLicenseText(withPhotos: includePhotos),
        photos: includePhotos ? photos : const {},
      );
    }

    Uint8List bytes;
    try {
      bytes = encode(includePhotos: withPhotos);
    } on BoardFileException {
      if (!withPhotos) rethrow;
      // Com as fotos passou do limite: oferece o arquivo sem elas.
      if (!context.mounted) return;
      if (!await _askWithoutPhotos(context)) return;
      withPhotos = false;
      bytes = encode(includePhotos: false);
    }
    if (!scope.editMode.isEditing) return;

    messenger.hideCurrentSnackBar();
    onPrepared();
    final saved = await scope.boardFiles.save(
      bytes: bytes,
      fileName: board == null
          ? allBoardsFileName(DateTime.now())
          : boardFileName(board.name),
    );
    if (saved) say(l10n.boardFileSaved(boards.length));
  } on BoardFileException {
    say(l10n.boardFileTooLarge); // o único erro possível ao gerar
  } on Exception catch (error) {
    debugPrint('Falha ao exportar o arquivo: $error');
    say(l10n.boardFileExportFailed);
  }
}

/// `true` = com fotos, `false` = sem fotos, `null` = cancelar.
Future<bool?> _askPhotos(BuildContext context, {required int count}) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.boardFilePhotosTitle),
        content: Text(l10n.boardFilePhotosBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.boardFilePhotosExclude),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.boardFilePhotosInclude),
          ),
        ],
      );
    },
  );
}

/// `true` = exportar sem as fotos.
Future<bool> _askWithoutPhotos(BuildContext context) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.boardFileTooLarge),
        content: Text(l10n.boardFilePhotosTooLargeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.boardFilePhotosExclude),
          ),
        ],
      );
    },
  );
  return answer ?? false;
}

/// O texto de licença que acompanha o arquivo, nos três idiomas do app: quem
/// recebe o arquivo pode usar outro idioma (ADR-023). A atribuição do ARASAAC
/// aparece uma vez por idioma (ADR-068). Com fotos, diz também que elas são de
/// quem criou as pranchas e não são do ARASAAC (ADR-065).
String boardFileLicenseText({bool withPhotos = false}) {
  final paragraphs = <String>{};
  for (final code in const ['pt', 'es', 'en']) {
    final texts = lookupAppLocalizations(Locale(code));
    paragraphs
      ..add(texts.creditsArasaacBody)
      ..add(texts.creditsArasaacTerms);
  }
  if (withPhotos) {
    for (final code in const ['pt', 'es', 'en']) {
      paragraphs.add(lookupAppLocalizations(Locale(code)).boardFilePhotosLicense);
    }
  }
  return '${paragraphs.join('\n\n')}\n';
}
