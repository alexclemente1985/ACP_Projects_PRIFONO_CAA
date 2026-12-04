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
    final bytes = BoardFileCodec.encode(
      boards,
      licenseText: boardFileLicenseText(),
    );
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

/// O texto de licença que acompanha o arquivo, nos três idiomas do app: quem
/// recebe o arquivo pode usar outro idioma (ADR-023).
String boardFileLicenseText() {
  final paragraphs = <String>{};
  for (final code in const ['pt', 'es', 'en']) {
    final texts = lookupAppLocalizations(Locale(code));
    paragraphs
      ..add(texts.creditsArasaacOfficial)
      ..add(texts.creditsArasaacBody)
      ..add(texts.creditsArasaacTerms);
  }
  return '${paragraphs.join('\n\n')}\n';
}
