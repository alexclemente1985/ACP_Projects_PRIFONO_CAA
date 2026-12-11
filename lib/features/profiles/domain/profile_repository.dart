import 'package:prifono_caa/features/profiles/domain/profile.dart';

/// Contrato de acesso aos perfis (ADR-052). Há sempre pelo menos um.
abstract interface class ProfileRepository {
  /// O perfil cujas pranchas são listadas, criadas e importadas agora.
  int get currentProfileId;

  /// Perfis na ordem em que foram criados.
  Future<List<Profile>> listProfiles();

  /// Passa a usar o perfil [id]. Lança NotFoundException se não existir.
  Future<void> selectProfile(int id);

  /// Cria um perfil sem pranchas. NÃO muda o perfil atual. Lança
  /// [ArgumentError] se o nome for vazio.
  Future<Profile> createProfile(String name);

  /// Lança NotFoundException se não existir e [ArgumentError] se o nome for
  /// vazio.
  Future<Profile> renameProfile(int id, String name);

  /// Quantas pranchas o perfil tem (a confirmação de apagar mostra).
  Future<int> countBoards(int profileId);

  /// Apaga o perfil com as pranchas e os cards dele. Apagar um perfil que não
  /// existe não faz nada. O último perfil não pode ser apagado
  /// ([StateError]). Se era o atual, o primeiro dos que sobraram passa a ser.
  Future<void> deleteProfile(int id);
}
