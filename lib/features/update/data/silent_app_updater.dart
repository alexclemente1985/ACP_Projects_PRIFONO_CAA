import 'package:prifono_caa/features/update/domain/app_updater.dart';

/// Nunca há versão nova. É o padrão do `AppScope` (testes) e o que o
/// `main.dart` usa fora do Android (ADR-073).
class SilentAppUpdater implements AppUpdater {
  const SilentAppUpdater();

  @override
  Future<UpdateStatus> check() => Future<UpdateStatus>.value(UpdateStatus.none);

  @override
  Future<UpdateDownload> download() {
    return Future<UpdateDownload>.value(UpdateDownload.failed);
  }

  @override
  Future<bool> install() => Future<bool>.value(false);
}
