import 'dart:async';

import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/tutorial/presentation/tutorial_page.dart';

/// Abre o tutorial por cima da tela atual. Fechar volta ao mesmo lugar, com o
/// modo de uso ou de edição como estava (ADR-069).
Future<void> openTutorial(BuildContext context) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (routeContext) => TutorialPage(
        firstRun: false,
        onDone: () => Navigator.of(routeContext).pop(),
      ),
    ),
  );
}

/// O botão "?" da barra, sempre visível: nas telas de pranchas e da prancha,
/// inclusive no modo de uso (ADR-069).
class HelpButton extends StatelessWidget {
  const HelpButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.tutorialHelpTooltip,
      icon: const Icon(Icons.help_outline),
      onPressed: () => unawaited(openTutorial(context)),
    );
  }
}
