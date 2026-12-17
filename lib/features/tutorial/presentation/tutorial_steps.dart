import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';

/// Um cartão de um passo: ícone, título curto e a explicação.
class TutorialItem {
  const TutorialItem(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

/// Um passo do tutorial (ADR-069 e 076): o desenho (ícones, sem capturas de
/// tela e sem pictogramas do ARASAAC), o título, a frase de apoio e os
/// cartões.
class TutorialStep {
  const TutorialStep({
    required this.art,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  /// Ícones do desenho, em ordem; o primeiro é o destacado.
  final List<IconData> art;
  final String title;
  final String subtitle;
  final List<TutorialItem> items;
}

/// O roteiro, na ordem em que aparece.
///
/// [withUpdates]: inclui o cartão "Atualizações" do passo 6. O aviso de versão
/// nova existe só no Android (pelo Google Play, ADR-073), então no iOS o
/// cartão fica de fora (ADR-079); o iOS tem 3 cartões no passo 6.
List<TutorialStep> tutorialSteps(
  AppLocalizations l10n, {
  bool withUpdates = true,
}) {
  return [
    TutorialStep(
      art: const [Icons.touch_app, Icons.volume_up],
      title: l10n.tutorialStep1Title,
      subtitle: l10n.tutorialStep1Subtitle,
      items: [
        TutorialItem(
          Icons.touch_app,
          l10n.tutorialStep1Item1Title,
          l10n.tutorialStep1Item1Body,
        ),
        TutorialItem(
          Icons.grid_view,
          l10n.tutorialStep1Item2Title,
          l10n.tutorialStep1Item2Body,
        ),
      ],
    ),
    TutorialStep(
      art: const [Icons.view_agenda, Icons.volume_up, Icons.backspace],
      title: l10n.tutorialStep2Title,
      subtitle: l10n.tutorialStep2Subtitle,
      items: [
        TutorialItem(
          Icons.volume_up,
          l10n.tutorialStep2Item1Title,
          l10n.tutorialStep2Item1Body,
        ),
        TutorialItem(
          Icons.backspace,
          l10n.tutorialStep2Item2Title,
          l10n.tutorialStep2Item2Body,
        ),
        TutorialItem(
          Icons.drag_indicator,
          l10n.tutorialStep2Item3Title,
          l10n.tutorialStep2Item3Body,
        ),
      ],
    ),
    TutorialStep(
      art: const [Icons.lock_outline, Icons.dialpad],
      title: l10n.tutorialStep3Title,
      subtitle: l10n.tutorialStep3Subtitle,
      items: [
        TutorialItem(
          Icons.lock_open_outlined,
          l10n.tutorialStep3Item1Title,
          l10n.tutorialStep3Item1Body,
        ),
        TutorialItem(
          Icons.dialpad,
          l10n.tutorialStep3Item2Title,
          l10n.tutorialStep3Item2Body,
        ),
        TutorialItem(
          Icons.schedule,
          l10n.tutorialStep3Item3Title,
          l10n.tutorialStep3Item3Body,
        ),
      ],
    ),
    TutorialStep(
      art: const [Icons.add, Icons.edit, Icons.open_with],
      title: l10n.tutorialStep4Title,
      subtitle: l10n.tutorialStep4Subtitle,
      items: [
        TutorialItem(
          Icons.add,
          l10n.tutorialStep4Item1Title,
          l10n.tutorialStep4Item1Body,
        ),
        TutorialItem(
          Icons.open_with,
          l10n.tutorialStep4Item2Title,
          l10n.tutorialStep4Item2Body,
        ),
        TutorialItem(
          Icons.accessibility_new,
          l10n.tutorialStep4Item3Title,
          l10n.tutorialStep4Item3Body,
        ),
      ],
    ),
    TutorialStep(
      art: const [Icons.print, Icons.picture_as_pdf, Icons.file_download],
      title: l10n.tutorialStep5Title,
      subtitle: l10n.tutorialStep5Subtitle,
      items: [
        TutorialItem(
          Icons.more_vert,
          l10n.tutorialStep5Item1Title,
          l10n.tutorialStep5Item1Body,
        ),
        TutorialItem(
          Icons.folder_copy,
          l10n.tutorialStep5Item2Title,
          l10n.tutorialStep5Item2Body,
        ),
        TutorialItem(
          Icons.cloud_upload,
          l10n.tutorialStep5Item3Title,
          l10n.tutorialStep5Item3Body,
        ),
      ],
    ),
    TutorialStep(
      art: const [Icons.people, Icons.settings, Icons.help_outline],
      title: l10n.tutorialStep6Title,
      subtitle: l10n.tutorialStep6Subtitle,
      items: [
        TutorialItem(
          Icons.people,
          l10n.tutorialStep6Item1Title,
          l10n.tutorialStep6Item1Body,
        ),
        TutorialItem(
          Icons.settings,
          l10n.tutorialStep6Item2Title,
          l10n.tutorialStep6Item2Body,
        ),
        TutorialItem(
          Icons.help_outline,
          l10n.tutorialStep6Item3Title,
          l10n.tutorialStep6Item3Body,
        ),
        if (withUpdates)
          TutorialItem(
            Icons.system_update,
            l10n.tutorialStep6Item4Title,
            l10n.tutorialStep6Item4Body,
          ),
      ],
    ),
  ];
}
