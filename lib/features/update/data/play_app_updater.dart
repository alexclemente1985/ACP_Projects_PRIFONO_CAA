import 'package:in_app_update/in_app_update.dart';
import 'package:prifono_caa/features/update/domain/app_updater.dart';

/// Atualização "flexível" do Google Play (ADR-058, D1; ADR-073): o download
/// corre com o app em uso e a instalação só acontece quando a pessoa pede.
///
/// Só funciona em app instalado pela Play; fora disso o plugin lança e este
/// adaptador responde como se não houvesse versão nova. Só Android.
class PlayAppUpdater implements AppUpdater {
  const PlayAppUpdater();

  @override
  Future<UpdateStatus> check() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      return statusOf(
        availability: info.updateAvailability,
        flexibleAllowed: info.flexibleUpdateAllowed,
        install: info.installStatus,
      );
    } on Exception {
      return UpdateStatus.none;
    }
  }

  @override
  Future<UpdateDownload> download() async {
    try {
      final result = await InAppUpdate.startFlexibleUpdate();
      return switch (result) {
        AppUpdateResult.success => UpdateDownload.downloaded,
        AppUpdateResult.userDeniedUpdate => UpdateDownload.declined,
        AppUpdateResult.inAppUpdateFailed => UpdateDownload.failed,
      };
    } on Exception {
      return UpdateDownload.failed;
    }
  }

  @override
  Future<bool> install() async {
    try {
      await InAppUpdate.completeFlexibleUpdate();
      return true;
    } on Exception {
      return false;
    }
  }

  /// Traduz a resposta da Play. O estado da instalação vem primeiro: um
  /// download já feito (ou em curso) continua valendo entre uma abertura e
  /// outra do app.
  static UpdateStatus statusOf({
    required UpdateAvailability availability,
    required bool flexibleAllowed,
    required InstallStatus install,
  }) {
    switch (install) {
      case InstallStatus.downloaded:
        return UpdateStatus.downloaded;
      case InstallStatus.pending:
      case InstallStatus.downloading:
      case InstallStatus.installing:
        return UpdateStatus.downloading;
      case InstallStatus.unknown:
      case InstallStatus.installed:
      case InstallStatus.failed:
      case InstallStatus.canceled:
        break;
    }
    final offered = availability == UpdateAvailability.updateAvailable;
    return offered && flexibleAllowed
        ? UpdateStatus.available
        : UpdateStatus.none;
  }
}
