import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_file/data/symbol_downloader.dart';
import 'package:prifono_caa/features/board_file/domain/board_collector.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/board_file/domain/full_backup_codec.dart';
import 'package:prifono_caa/features/board_file/domain/restore_plan.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';

/// Importa um arquivo `.privox` (ADR-054). Só acrescenta: pranchas ao perfil
/// em uso ou, se for um backup geral, os perfis dele (ADR-074). Devolve `true`
/// se gravou.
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
    final backup = FullBackupCodec.tryDecode(bytes);
    if (backup != null) {
      if (!context.mounted) return false;
      return await _restoreBackup(context, backup, say);
    }
    final file = BoardFileCodec.decodeFile(bytes);
    final incoming = file.boards;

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

    // As fotos entram com nomes novos, gerados aqui: o nome que vem do
    // arquivo nunca vira nome de arquivo no aparelho (ADR-065).
    final saved = <String, String>{};
    try {
      for (final MapEntry(key: name, value: jpeg) in file.photos.entries) {
        saved[name] = await scope.photos.save(jpeg);
      }
      final existing = await scope.boards.listBoards();
      final created = await scope.boards.importBoards(
        withUniqueNames(
          withPhotoNames(incoming, saved),
          [for (final board in existing) board.name],
        ),
      );
      say(l10n.boardFileImported(created.length));
      return true;
    } on Object {
      // Tudo ou nada: se algo falhou, as fotos já gravadas saem também.
      for (final name in saved.values) {
        await scope.photos.delete(name);
      }
      rethrow;
    }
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

/// Acrescenta os perfis de um backup e passa a usar o primeiro deles. Os
/// erros sobem para [importBoardFile], que avisa.
Future<bool> _restoreBackup(
  BuildContext context,
  List<ProfileBackup> backup,
  void Function(String text, {Duration duration}) say,
) async {
  // Capturados ANTES dos awaits.
  final scope = AppScope.of(context);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  if (!await _confirmRestore(context, backup.length)) return false;

  say(l10n.backupRestoring, duration: const Duration(minutes: 5));
  final missing = await SymbolDownloader(scope.symbolImages).download([
    for (final item in backup)
      for (final board in item.profile.boards)
        for (final card in board.cards) ?card.content.symbol,
  ]);
  if (missing > 0) {
    messenger.hideCurrentSnackBar();
    if (!context.mounted) return false;
    if (!await _confirmMissing(context, missing)) return false;
  }

  final saved = <String>[];
  final int first;
  try {
    final incoming = <NewProfile>[];
    for (final item in backup) {
      final renamed = <String, String>{};
      for (final MapEntry(key: name, value: jpeg) in item.photos.entries) {
        final fresh = await scope.photos.save(jpeg);
        saved.add(fresh);
        renamed[name] = fresh;
      }
      incoming.add(
        NewProfile(
          name: item.profile.name,
          boards: withPhotoNames(item.profile.boards, renamed),
        ),
      );
    }
    final existing = await scope.boards.listProfiles();
    final plan = planRestore(
      incoming,
      existing: existing,
      boardsInFirst: await scope.boards.countBoards(existing.first.id),
      defaultName: l10n.profileDefaultName,
    );
    first = await scope.boards.importProfiles(plan.profiles, into: plan.into);
  } on Object {
    // Tudo ou nada: se algo falhou, as fotos já gravadas saem também.
    for (final name in saved) {
      await scope.photos.delete(name);
    }
    rethrow;
  }

  // Daqui em diante o backup já está gravado: as fotos ficam.
  await scope.profiles.showRestored(first);
  // A frase tem cards (e fotos) do perfil anterior.
  scope.sentence.clear();
  say(l10n.backupRestored(backup.length));
  return true;
}

Future<bool> _confirmRestore(BuildContext context, int profiles) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.backupRestoreTitle),
        content: Text(l10n.backupRestoreBody(profiles)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.backupRestore),
          ),
        ],
      );
    },
  );
  return answer ?? false;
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
