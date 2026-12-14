import 'dart:async';

import 'package:prifono_caa/features/update/domain/app_updater.dart';

/// Loja de mentira: responde [status] e deixa o teste decidir quando o
/// download termina ([finishDownload]).
class FakeAppUpdater implements AppUpdater {
  FakeAppUpdater({this.status = UpdateStatus.none});

  UpdateStatus status;
  bool installOk = true;

  int checks = 0;
  int downloads = 0;
  int installs = 0;

  /// Se preenchido, o próximo [check] só responde quando ele for completado.
  Completer<UpdateStatus>? pendingCheck;

  Completer<UpdateDownload>? _download;

  void finishDownload(UpdateDownload result) => _download!.complete(result);

  @override
  Future<UpdateStatus> check() {
    checks++;
    return pendingCheck?.future ?? Future<UpdateStatus>.value(status);
  }

  @override
  Future<UpdateDownload> download() {
    downloads++;
    final completer = Completer<UpdateDownload>();
    _download = completer;
    return completer.future;
  }

  @override
  Future<bool> install() {
    installs++;
    return Future<bool>.value(installOk);
  }
}
