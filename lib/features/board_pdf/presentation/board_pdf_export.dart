import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';
import 'package:prifono_caa/features/board_pdf/domain/sheet_footer.dart';
import 'package:prifono_caa/features/board_pdf/domain/sheet_geometry.dart';
import 'package:prifono_caa/features/board_pdf/presentation/board_sheet_assembler.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';

enum BoardPdfTarget { printer, share }

/// Monta o PDF de [board] e entrega à impressão ou ao compartilhamento do
/// sistema (ADR-053).
///
/// [onPrepared] é chamado quando o preparo terminou e a janela do sistema vai
/// abrir. [origin] posiciona o compartilhamento no iPad.
///
/// Se a edição travar durante o preparo (segundo plano ou inatividade), nada
/// mais é aberto.
Future<void> exportBoardPdf(
  BuildContext context,
  Board board, {
  required BoardPdfTarget target,
  required VoidCallback onPrepared,
  Rect? origin,
}) async {
  // Capturados ANTES dos awaits.
  final scope = AppScope.of(context);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  void say(String text, {Duration duration = const Duration(seconds: 4)}) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: duration));
  }

  /// Tira o "Preparando…" quando se desiste porque a edição travou. Se foi por
  /// inatividade, o vigia já trocou o aviso pelo dele, que deve ficar.
  void dismissPreparing() {
    if (!scope.editMode.lastLockWasIdle) messenger.hideCurrentSnackBar();
  }

  try {
    final cards = await scope.boards.listCards(board.id);
    if (cards.isEmpty) {
      say(l10n.pdfEmptyBoard);
      return;
    }
    // Fica na tela até o fim: uma prancha grande leva vários segundos.
    say(l10n.pdfPreparing, duration: const Duration(minutes: 1));
    final assembled = await BoardSheetAssembler(
      scope.symbolImages,
      photos: scope.photos,
    ).assemble(board, cards);
    if (!context.mounted || !scope.editMode.isEditing) {
      dismissPreparing();
      return;
    }
    if (assembled.missingImages > 0) {
      messenger.hideCurrentSnackBar();
      final proceed = await _confirmMissing(
        context,
        assembled.missingImages,
        photos: assembled.missingPhotos > 0,
      );
      if (!proceed || !scope.editMode.isEditing) return;
    }

    final bytes = await scope.pdfRenderer.render(
      assembled.sheet,
      footerLines: sheetFooterLines(
        hasPictogram: assembled.hasPictogram,
        hasPhoto: assembled.hasPhoto,
        official: l10n.creditsArasaacOfficial,
        localized: l10n.creditsArasaacBody,
        terms: l10n.creditsArasaacTerms,
        photos: l10n.pdfPhotosNotice,
      ),
    );
    if (!scope.editMode.isEditing) {
      dismissPreparing();
      return;
    }

    messenger.hideCurrentSnackBar();
    onPrepared();
    final fileName = pdfFileName(board.name);
    switch (target) {
      case BoardPdfTarget.printer:
        await scope.pdfOutput.printPdf(
          bytes: bytes,
          // Nome do trabalho de impressão, sem a extensão.
          name: fileName.substring(0, fileName.length - '.pdf'.length),
          landscape: sheetIsLandscape(
            columns: board.gridColumns,
            rows: board.gridRows,
          ),
        );
      case BoardPdfTarget.share:
        await scope.pdfOutput.sharePdf(
          bytes: bytes,
          fileName: fileName,
          origin: origin,
        );
    }
  } on Exception catch (error) {
    debugPrint('Falha ao gerar o PDF: $error');
    say(l10n.pdfFailed);
  }
}

/// Faltam figuras: o usuário decide se quer o PDF assim mesmo. Com [photos],
/// o texto não pode falar só em pictogramas nem em internet.
Future<bool> _confirmMissing(
  BuildContext context,
  int count, {
  required bool photos,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => _MissingImagesDialog(count: count, photos: photos),
  );
  return answer ?? false;
}

class _MissingImagesDialog extends StatelessWidget {
  const _MissingImagesDialog({required this.count, required this.photos});

  final int count;
  final bool photos;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(
        photos ? l10n.pdfMissingImagesTitle : l10n.pdfMissingTitle,
      ),
      content: Text(
        photos
            ? l10n.pdfMissingImagesMessage(count)
            : l10n.pdfMissingMessage(count),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.pdfMissingContinue),
        ),
      ],
    );
  }
}
