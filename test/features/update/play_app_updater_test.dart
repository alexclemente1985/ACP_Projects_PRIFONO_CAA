import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:prifono_caa/features/update/data/play_app_updater.dart';
import 'package:prifono_caa/features/update/domain/app_updater.dart';

UpdateStatus _status({
  UpdateAvailability availability = UpdateAvailability.updateAvailable,
  bool flexibleAllowed = true,
  InstallStatus install = InstallStatus.unknown,
}) {
  return PlayAppUpdater.statusOf(
    availability: availability,
    flexibleAllowed: flexibleAllowed,
    install: install,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('versão nova que aceita o fluxo flexível é oferecida', () {
    expect(_status(), UpdateStatus.available);
  });

  test('sem versão nova ou sem fluxo flexível, nada', () {
    expect(
      _status(availability: UpdateAvailability.updateNotAvailable),
      UpdateStatus.none,
    );
    expect(
      _status(availability: UpdateAvailability.unknown),
      UpdateStatus.none,
    );
    expect(_status(flexibleAllowed: false), UpdateStatus.none);
  });

  test('download feito ou em curso vale mais que a oferta', () {
    expect(
      _status(
        availability: UpdateAvailability.developerTriggeredUpdateInProgress,
        flexibleAllowed: false,
        install: InstallStatus.downloaded,
      ),
      UpdateStatus.downloaded,
    );
    for (final install in [
      InstallStatus.pending,
      InstallStatus.downloading,
      InstallStatus.installing,
    ]) {
      expect(_status(install: install), UpdateStatus.downloading);
    }
  });

  test('download cancelado ou com erro volta a oferecer', () {
    expect(_status(install: InstallStatus.canceled), UpdateStatus.available);
    expect(_status(install: InstallStatus.failed), UpdateStatus.available);
  });

  test('sem o Google Play nada é oferecido e nada quebra', () async {
    // Nos testes não há o lado Android do plugin: ele lança.
    const updater = PlayAppUpdater();

    expect(await updater.check(), UpdateStatus.none);
    expect(await updater.download(), UpdateDownload.failed);
    expect(await updater.install(), isFalse);
  });
}
