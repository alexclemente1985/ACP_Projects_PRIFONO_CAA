import 'package:flutter/foundation.dart';
import 'package:prifono_caa/features/boards/domain/new_board.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';

/// Perfil que ainda não tem id, com as pranchas dele: é o que vem de um backup
/// e vai para o banco de uma vez só (ADR-074).
@immutable
class NewProfile {
  const NewProfile({required this.name, this.boards = const []});

  /// Vazio = o primeiro perfil, que nunca recebeu nome.
  final String name;

  /// Os links entre pranchas valem dentro desta lista.
  final List<NewBoard> boards;

  NewProfile renamed(String newName) {
    return NewProfile(name: newName, boards: boards);
  }
}

/// Confere um lote inteiro ANTES de gravar. Com [into], o primeiro perfil vai
/// para um que já existe e pode ficar sem nome; os demais exigem nome. Lança
/// [ArgumentError] (ou [RangeError]).
void checkNewProfiles(List<NewProfile> profiles, {int? into}) {
  if (profiles.isEmpty) {
    throw ArgumentError.value(profiles, 'profiles', 'não pode ser vazio');
  }
  for (var i = 0; i < profiles.length; i++) {
    if (i > 0 || into == null) Profile.checkName(profiles[i].name);
    checkNewBoards(profiles[i].boards);
  }
}
