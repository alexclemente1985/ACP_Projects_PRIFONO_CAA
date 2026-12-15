import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';

/// O nome a mostrar: o primeiro perfil nasce sem nome (migração v4) e aparece
/// com o nome padrão, no idioma do app.
String profileLabel(AppLocalizations l10n, Profile profile) {
  return profile.name.isEmpty ? l10n.profileDefaultName : profile.name;
}
