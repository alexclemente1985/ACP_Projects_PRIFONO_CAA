import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';

/// Texto de cada motivo para uma foto não virar foto de card (ADR-064).
String photoErrorText(AppLocalizations l10n, PhotoError kind) {
  switch (kind) {
    case PhotoError.tooLarge:
      return l10n.photoErrorTooLarge;
    case PhotoError.unreadable:
      return l10n.photoErrorUnreadable;
    case PhotoError.pickerFailed:
      return l10n.photoErrorPickerFailed;
    case PhotoError.saveFailed:
      return l10n.photoErrorSaveFailed;
  }
}
