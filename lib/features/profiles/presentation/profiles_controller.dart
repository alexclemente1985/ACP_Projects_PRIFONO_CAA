import 'package:flutter/foundation.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';
import 'package:prifono_caa/features/profiles/domain/profile_repository.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';

/// Os perfis e qual está em uso. A escolha fica gravada nas preferências, e o
/// app abre no mesmo perfil.
///
/// As operações de escrita deixam a [Exception] subir para a tela avisar.
class ProfilesController extends ChangeNotifier {
  ProfilesController({
    required this._repository,
    required this._settings,
  });

  final ProfileRepository _repository;
  final SettingsController _settings;

  List<Profile> _profiles = const [];

  /// Vazia até o primeiro [load].
  List<Profile> get profiles => _profiles;

  int get currentId => _repository.currentProfileId;

  /// `null` antes do primeiro [load].
  Profile? get current {
    for (final profile in _profiles) {
      if (profile.id == currentId) return profile;
    }
    return null;
  }

  /// O nome do perfil só aparece no título com dois ou mais (ADR-069).
  bool get hasMany => _profiles.length > 1;

  /// Lê os perfis e volta ao que estava em uso. Chamar depois de carregar as
  /// preferências e antes de ler as pranchas. Nunca lança: se a leitura
  /// falhar, o app segue com o que tinha.
  Future<void> load() async {
    try {
      final loaded = await _repository.listProfiles();
      final stored = _settings.currentProfileId;
      if (stored != null && loaded.any((profile) => profile.id == stored)) {
        await _repository.selectProfile(stored);
      } else if (!loaded.any((profile) => profile.id == currentId)) {
        // O perfil gravado não existe mais: usa o primeiro.
        await _repository.selectProfile(loaded.first.id);
      }
      _profiles = loaded;
      notifyListeners();
    } on Exception catch (error) {
      debugPrint('Falha ao ler os perfis: $error');
    }
  }

  Future<void> select(int id) async {
    await _repository.selectProfile(id);
    await _remember();
    notifyListeners();
  }

  /// Cria e já passa a usar o perfil novo.
  Future<Profile> create(String name) async {
    final profile = await _repository.createProfile(name);
    await _repository.selectProfile(profile.id);
    _profiles = await _repository.listProfiles();
    await _remember();
    notifyListeners();
    return profile;
  }

  Future<void> rename(int id, String name) async {
    await _repository.renameProfile(id, name);
    _profiles = await _repository.listProfiles();
    notifyListeners();
  }

  Future<int> boardCount(int id) => _repository.countBoards(id);

  Future<void> delete(int id) async {
    await _repository.deleteProfile(id);
    _profiles = await _repository.listProfiles();
    await _remember();
    notifyListeners();
  }

  /// Depois de restaurar um backup (ADR-074): relê a lista e passa a usar o
  /// perfil [id].
  Future<void> showRestored(int id) async {
    await _repository.selectProfile(id);
    _profiles = await _repository.listProfiles();
    await _remember();
    notifyListeners();
  }

  /// Não conseguir gravar a escolha não desfaz a troca: na próxima abertura o
  /// app volta ao perfil anterior.
  Future<void> _remember() async {
    try {
      await _settings.setCurrentProfileId(currentId);
    } on Exception catch (error) {
      debugPrint('Falha ao gravar o perfil em uso: $error');
    }
  }
}
