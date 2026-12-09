import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';

/// Aviso da PRIMEIRA foto (ADR-061, decisão 6.2): as fotos ficam só no
/// aparelho; para não perdê-las, exportar e guardar o arquivo fora dele. Quem
/// chama mostra uma vez só (`SettingsController.photoNoticeSeen`).
Future<void> showFirstPhotoNotice(BuildContext context) {
  return _showNotice(
    context,
    title: (l10n) => l10n.photoNoticeTitle,
    body: (l10n) => l10n.photoNoticeBody,
  );
}

/// Aviso de muitas fotos (ADR-061, decisão 6): passou de
/// [PhotoStore.backupWarningBytes], perto do limite de 25 MB da cópia de
/// segurança do Android. Só no Android: nas outras plataformas não há esse
/// limite e o texto não valeria. Devolve `true` se mostrou.
Future<bool> showPhotoSizeNotice(BuildContext context, int totalBytes) async {
  if (Theme.of(context).platform != TargetPlatform.android) return false;
  if (totalBytes <= PhotoStore.backupWarningBytes) return false;
  final megabytes = (totalBytes / (1024 * 1024)).round();
  await _showNotice(
    context,
    title: (l10n) => l10n.photoSizeNoticeTitle,
    body: (l10n) => l10n.photoSizeNoticeBody(megabytes),
  );
  return true;
}

Future<void> _showNotice(
  BuildContext context, {
  required String Function(AppLocalizations l10n) title,
  required String Function(AppLocalizations l10n) body,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext);
      return AlertDialog(
        title: Text(title(l10n)),
        content: SingleChildScrollView(child: Text(body(l10n))),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.photoNoticeOk),
          ),
        ],
      );
    },
  );
}
