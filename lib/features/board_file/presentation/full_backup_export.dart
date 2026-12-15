import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_file/domain/board_collector.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/board_file/domain/full_backup_codec.dart';
import 'package:prifono_caa/features/board_file/presentation/board_file_export.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';

/// Salva o backup geral: todos os perfis num arquivo só (ADR-074).
///
/// Sempre confirma antes, porque o arquivo leva os nomes dos perfis e não tem
/// senha. [onPrepared] é chamado antes de a janela do sistema abrir. Se a
/// edição travar durante o preparo, nada é aberto.
Future<void> exportFullBackup(
  BuildContext context, {
  required VoidCallback onPrepared,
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
    final profiles = <NewProfile>[];
    for (final profile in await scope.boards.listProfiles()) {
      profiles.add(
        NewProfile(
          name: profile.name,
          boards: await collectBoards(scope.boards, profileId: profile.id),
        ),
      );
    }
    final boards = [for (final profile in profiles) ...profile.boards];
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

    if (!context.mounted) return;
    var withPhotos = await _confirmBackup(
      context,
      profiles: profiles.length,
      photos: photos.length,
    );
    if (withPhotos == null) return; // Cancelar

    Uint8List encode({required bool includePhotos}) {
      return FullBackupCodec.encode(
        profiles,
        licenseText: boardFileLicenseText(withPhotos: includePhotos),
        photos: includePhotos ? photos : const {},
      );
    }

    Uint8List bytes;
    try {
      bytes = encode(includePhotos: withPhotos);
    } on BoardFileException {
      if (!withPhotos) rethrow;
      // Com as fotos passou do limite: oferece o backup sem elas.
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
      fileName: backupFileName(DateTime.now()),
    );
    if (saved) say(l10n.backupSaved(profiles.length));
  } on BoardFileException {
    say(l10n.boardFileTooLarge); // o único erro possível ao gerar
  } on Exception catch (error) {
    debugPrint('Falha ao gerar o backup: $error');
    say(l10n.boardFileExportFailed);
  }
}

/// `true` = com fotos, `false` = sem fotos (ou não há foto), `null` = cancelar.
Future<bool?> _confirmBackup(
  BuildContext context, {
  required int profiles,
  required int photos,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final hasPhotos = photos > 0;
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.backupMenu),
        content: Text(
          [
            l10n.backupBody(profiles),
            if (hasPhotos) l10n.backupPhotos(photos),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          if (hasPhotos) ...[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.boardFilePhotosExclude),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.boardFilePhotosInclude),
            ),
          ] else
            FilledButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.backupSave),
            ),
        ],
      );
    },
  );
}

/// `true` = salvar sem as fotos.
Future<bool> _askWithoutPhotos(BuildContext context) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.boardFileTooLarge),
        content: Text(l10n.backupTooLargeBody),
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
