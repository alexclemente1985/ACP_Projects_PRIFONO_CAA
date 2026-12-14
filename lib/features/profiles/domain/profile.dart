import 'package:flutter/foundation.dart';

/// Perfil: um conjunto separado de pranchas no mesmo aparelho (ADR-052). Tem
/// só um nome ou código escolhido pela pessoa, sem dados pessoais.
@immutable
class Profile {
  const Profile({required this.id, required this.name});

  /// Tamanho máximo do nome (ADR-071).
  static const int maxNameLength = 40;

  final int id;

  /// Vazio = o primeiro perfil, que ainda não recebeu nome: a tela mostra um
  /// nome padrão no idioma do app.
  final String name;

  /// Regra: o nome é obrigatório (sem espaços nas pontas). Devolve o nome
  /// limpo ou lança [ArgumentError].
  static String checkName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) {
      throw ArgumentError.value(name, 'name', 'não pode ser vazio');
    }
    return clean;
  }

  @override
  bool operator ==(Object other) =>
      other is Profile && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'Profile($id, $name)';
}
