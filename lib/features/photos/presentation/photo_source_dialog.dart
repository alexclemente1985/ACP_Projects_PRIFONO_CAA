import 'package:flutter/material.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/photos/domain/photo_source.dart';

/// Pergunta de onde vem a foto do card: "Tirar foto" ou "Escolher da galeria"
/// (ADR-064). Devolve `null` se a pessoa desistir.
Future<PhotoSource?> showPhotoSourceDialog(BuildContext context) {
  return showDialog<PhotoSource>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext);
      return SimpleDialog(
        title: Text(l10n.cardPhotoSourceTitle),
        children: [
          _SourceOption(
            icon: Icons.photo_camera_outlined,
            label: l10n.cardPhotoTake,
            onTap: () => Navigator.of(dialogContext).pop(PhotoSource.camera),
          ),
          _SourceOption(
            icon: Icons.photo_library_outlined,
            label: l10n.cardPhotoGallery,
            onTap: () => Navigator.of(dialogContext).pop(PhotoSource.gallery),
          ),
        ],
      );
    },
  );
}

/// Opção de 56 dp de altura, como os demais alvos de toque do editor.
class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SimpleDialogOption(
      onPressed: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            // O ícone é só visual: o texto ao lado já diz tudo.
            ExcludeSemantics(child: Icon(icon)),
            const SizedBox(width: 16),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    );
  }
}
