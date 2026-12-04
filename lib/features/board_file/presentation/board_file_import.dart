import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_file/data/symbol_downloader.dart';
import 'package:prifono_caa/features/board_file/domain/board_collector.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';

/// Importa um arquivo `.privox` (ADR-054). Só acrescenta pranchas. Devolve
/// `true` se gravou.
///
/// Precisa começar no modo de edição. A janela de arquivos leva o app a
/// segundo plano e trava a edição: a operação que o adulto começou é concluída
/// assim mesmo, e a edição continua travada.
Future<bool> importBoardFile(BuildContext context) async {
  // Capturados ANTES dos awaits.
  final scope = AppScope.of(context);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  if (!scope.editMode.isEditing) return false;

  void say(String text, {Duration duration = const Duration(seconds: 4)}) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: duration));
  }

  try {
    final bytes = await scope.boardFiles.pick();
    if (bytes == null) return false;
    final incoming = BoardFileCodec.decode(bytes);

    say(l10n.boardFileImporting, duration: const Duration(minutes: 5));
    // Antes de gravar: se faltar figura, ainda dá para desistir.
    final missing = await SymbolDownloader(scope.symbolImages).download([
      for (final board in incoming)
        for (final card in board.cards) ?card.content.symbol,
    ]);
    if (missing > 0) {
      messenger.hideCurrentSnackBar();
      if (!context.mounted) return false;
      if (!await _confirmMissing(context, missing)) return false;
    }

    final existing = await scope.boards.listBoards();
    final created = await scope.boards.importBoards(
      withUniqueNames(incoming, [for (final board in existing) board.name]),
    );
    say(l10n.boardFileImported(created.length));
    return true;
  } on BoardFileException catch (error) {
    say(switch (error.kind) {
      BoardFileError.invalid => l10n.boardFileInvalid,
      BoardFileError.tooLarge => l10n.boardFileTooLarge,
      BoardFileError.newerVersion => l10n.boardFileNewer,
    });
  } on Exception catch (error) {
    debugPrint('Falha ao importar o arquivo: $error');
    say(l10n.boardFileImportFailed);
  }
  return false;
}

Future<bool> _confirmMissing(BuildContext context, int count) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => _MissingImagesDialog(count: count),
  );
  return answer ?? false;
}

class _MissingImagesDialog extends StatelessWidget {
  const _MissingImagesDialog({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.pdfMissingTitle),
      content: Text(l10n.boardFileMissingMessage(count)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.boardFileMissingContinue),
        ),
      ],
    );
  }
}
