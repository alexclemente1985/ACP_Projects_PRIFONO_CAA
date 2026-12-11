import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/settings/data/in_memory_settings_repository.dart';
import 'package:prifono_caa/features/settings/domain/settings_repository.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';

// "TUTORIAL JÁ VISTO" NAS PREFERÊNCIAS (E12-3, ADR-069).

class _FailingRepository implements SettingsRepository {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {
    throw Exception('disco cheio');
  }
}

void main() {
  group('tutorial visto', () {
    test('por padrão (testes) o tutorial nunca abre sozinho', () {
      expect(SettingsController().shouldShowTutorial, isFalse);
    });

    test('com a opção ligada e sem ter visto, ele deve abrir', () {
      final settings = SettingsController(showTutorialOnFirstRun: true);

      expect(settings.shouldShowTutorial, isTrue);
    });

    test('marcar vale na hora, grava e não repete a gravação', () async {
      final repository = InMemorySettingsRepository();
      final settings = SettingsController(
        repository: repository,
        showTutorialOnFirstRun: true,
      );

      final saving = settings.markTutorialSeen();
      expect(settings.shouldShowTutorial, isFalse);
      await saving;

      expect(
        await repository.read(SettingsController.tutorialSeenKey),
        'true',
      );
    });

    test('persiste e recarrega em uma nova instância', () async {
      final repository = InMemorySettingsRepository();
      await SettingsController(
        repository: repository,
        showTutorialOnFirstRun: true,
      ).markTutorialSeen();

      final reloaded = SettingsController(
        repository: repository,
        showTutorialOnFirstRun: true,
      );
      expect(reloaded.shouldShowTutorial, isTrue); // antes de carregar
      await reloaded.load();

      expect(reloaded.shouldShowTutorial, isFalse);
    });

    test('quem atualiza da 1.0.x não tem a chave e vê o tutorial', () async {
      final repository = InMemorySettingsRepository();
      await repository.write(SettingsController.photoNoticeSeenKey, 'true');

      final settings = SettingsController(
        repository: repository,
        showTutorialOnFirstRun: true,
      );
      await settings.load();

      expect(settings.shouldShowTutorial, isTrue);
    });

    test('valor salvo estranho vale como "ainda não viu"', () async {
      final repository = InMemorySettingsRepository();
      await repository.write(SettingsController.tutorialSeenKey, 'talvez');

      final settings = SettingsController(
        repository: repository,
        showTutorialOnFirstRun: true,
      );
      await settings.load();

      expect(settings.shouldShowTutorial, isTrue);
    });

    test('falha ao gravar não desfaz nem derruba o app', () async {
      final settings = SettingsController(
        repository: _FailingRepository(),
        showTutorialOnFirstRun: true,
      );

      await settings.markTutorialSeen();

      expect(settings.shouldShowTutorial, isFalse);
    });
  });
}
