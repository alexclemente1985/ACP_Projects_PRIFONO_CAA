import 'package:prifono_caa/features/profiles/domain/new_profile.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';

/// Como um backup entra no aparelho (ADR-074): nada é apagado nem substituído.
class RestorePlan {
  const RestorePlan({required this.profiles, this.into});

  /// Os perfis do backup, já com os nomes que vão ter aqui.
  final List<NewProfile> profiles;

  /// Perfil que já existe e recebe o primeiro da lista; `null` = todos novos.
  final int? into;
}

/// Decide onde cada perfil entra.
///
/// Num aparelho novo (um perfil só, sem nome e sem pranchas), o primeiro do
/// backup ocupa esse lugar, e o resultado fica igual ao do aparelho antigo.
/// Nome que já existe ganha "(2)", "(3)"… (sem diferenciar maiúsculas).
/// [defaultName] é como o perfil sem nome aparece na tela.
RestorePlan planRestore(
  List<NewProfile> incoming, {
  required List<Profile> existing,
  required int boardsInFirst,
  required String defaultName,
}) {
  final only = existing.length == 1 ? existing.single : null;
  final into = only != null && only.name.isEmpty && boardsInFirst == 0
      ? only.id
      : null;

  String shown(String name) => name.isEmpty ? defaultName : name;
  final taken = <String>{
    if (into == null)
      for (final profile in existing) shown(profile.name).toLowerCase(),
  };

  final profiles = <NewProfile>[];
  for (final profile in incoming) {
    final base = shown(profile.name);
    var name = base;
    for (var n = 2; !taken.add(name.toLowerCase()); n++) {
      name = _numbered(base, n);
    }
    // O primeiro, se nunca teve nome, continua sem nome ao ocupar o lugar.
    final unnamed = into != null && profiles.isEmpty && profile.name.isEmpty;
    profiles.add(profile.renamed(unnamed ? '' : name));
  }
  return RestorePlan(profiles: profiles, into: into);
}

/// "Nome (2)", encurtando o nome se passar do tamanho aceito.
String _numbered(String base, int n) {
  final suffix = ' ($n)';
  final room = Profile.maxNameLength - suffix.length;
  final head = String.fromCharCodes(base.runes.take(room)).trimRight();
  return '$head$suffix';
}
