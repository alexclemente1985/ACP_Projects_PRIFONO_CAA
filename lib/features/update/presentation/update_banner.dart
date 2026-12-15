import 'dart:async';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/update/presentation/update_controller.dart';

/// Faixa "há uma versão nova", no alto da lista de pranchas e só no modo de
/// edição (ADR-073). Quem decide quando mostrar é a tela; aqui só se desenha.
/// No modo de uso aparece só o `UpdateIndicator` (ADR-075).
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({required this.controller, super.key});

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notice = controller.notice;

    final (String message, List<Widget> actions) = switch (notice) {
      UpdateNotice.none => ('', const <Widget>[]),
      UpdateNotice.available => (
          l10n.updateAvailable,
          [
            TextButton(
              onPressed: controller.dismiss,
              child: Text(l10n.updateNotNow),
            ),
            FilledButton(
              onPressed: () => unawaited(controller.download()),
              child: Text(l10n.updateNow),
            ),
          ],
        ),
      UpdateNotice.downloading => (l10n.updateDownloading, const <Widget>[]),
      UpdateNotice.ready => (
          l10n.updateReady,
          [
            TextButton(
              onPressed: controller.dismiss,
              child: Text(l10n.updateLater),
            ),
            FilledButton(
              onPressed: () => unawaited(controller.install()),
              child: Text(l10n.updateRestart),
            ),
          ],
        ),
      UpdateNotice.failed => (
          l10n.updateFailed,
          [
            TextButton(
              onPressed: controller.dismiss,
              child: Text(l10n.commonClose),
            ),
          ],
        ),
    };
    if (notice == UpdateNotice.none) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Região viva: o leitor de tela fala o aviso quando ele muda.
            Semantics(
              container: true,
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(child: Icon(Icons.system_update)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
