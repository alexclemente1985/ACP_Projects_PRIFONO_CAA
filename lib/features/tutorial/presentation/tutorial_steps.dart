import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';

/// Um passo do tutorial (ADR-069): o desenho (ícones, sem capturas de tela e
/// sem pictogramas do ARASAAC) e os textos.
class TutorialStep {
  const TutorialStep({required this.art, required this.title, required this.body});

  /// Ícones do desenho, em ordem; `null` vira uma seta entre dois ícones.
  final List<IconData?> art;
  final String title;
  final String body;
}

/// O roteiro, na ordem em que aparece.
List<TutorialStep> tutorialSteps(AppLocalizations l10n) {
  return [
    TutorialStep(
      art: const [Icons.touch_app_outlined, null, Icons.volume_up_outlined],
      title: l10n.tutorialStep1Title,
      body: l10n.tutorialStep1Body,
    ),
    TutorialStep(
      art: const [
        Icons.view_stream_outlined,
        null,
        Icons.volume_up_outlined,
        Icons.backspace_outlined,
        Icons.clear_all,
      ],
      title: l10n.tutorialStep2Title,
      body: l10n.tutorialStep2Body,
    ),
    TutorialStep(
      art: const [Icons.lock_outline, null, Icons.lock_open_outlined],
      title: l10n.tutorialStep3Title,
      body: l10n.tutorialStep3Body,
    ),
    TutorialStep(
      art: const [Icons.add, Icons.edit_outlined, Icons.open_with],
      title: l10n.tutorialStep4Title,
      body: l10n.tutorialStep4Body,
    ),
    TutorialStep(
      art: const [
        Icons.print_outlined,
        Icons.picture_as_pdf_outlined,
        Icons.import_export,
      ],
      title: l10n.tutorialStep5Title,
      body: l10n.tutorialStep5Body,
    ),
    TutorialStep(
      art: const [
        Icons.people_outline,
        Icons.settings_outlined,
        Icons.help_outline,
      ],
      title: l10n.tutorialStep6Title,
      body: l10n.tutorialStep6Body,
    ),
  ];
}
