import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/update/domain/app_updater.dart';
import 'package:prifono_caa/features/update/presentation/update_controller.dart';

import 'fake_app_updater.dart';

/// Deixa as respostas pendentes chegarem.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('o padrão nunca avisa', () async {
    final controller = UpdateController();

    await controller.refresh();

    expect(controller.notice, UpdateNotice.none);
  });

  test('cada resposta da loja vira um aviso', () async {
    const expected = {
      UpdateStatus.none: UpdateNotice.none,
      UpdateStatus.available: UpdateNotice.available,
      UpdateStatus.downloading: UpdateNotice.downloading,
      UpdateStatus.downloaded: UpdateNotice.ready,
    };

    for (final entry in expected.entries) {
      final controller = UpdateController(
        updater: FakeAppUpdater(status: entry.key),
      );

      await controller.refresh();

      expect(controller.notice, entry.value, reason: '${entry.key}');
    }
  });

  test('baixar e terminar leva ao pedido de reinício', () async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final controller = UpdateController(updater: updater);
    await controller.refresh();

    unawaited(controller.download());
    expect(controller.notice, UpdateNotice.downloading);

    updater.finishDownload(UpdateDownload.downloaded);
    await _settle();
    expect(controller.notice, UpdateNotice.ready);

    await controller.install();
    expect(updater.installs, 1);
  });

  test('recusar na janela da Play esconde o aviso até fechar o app', () async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final controller = UpdateController(updater: updater);
    await controller.refresh();

    unawaited(controller.download());
    updater.finishDownload(UpdateDownload.declined);
    await _settle();
    await controller.refresh();

    expect(controller.notice, UpdateNotice.none);
    expect(updater.checks, 1);
  });

  test('download que falha avisa', () async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final controller = UpdateController(updater: updater);
    await controller.refresh();

    unawaited(controller.download());
    updater.finishDownload(UpdateDownload.failed);
    await _settle();

    expect(controller.notice, UpdateNotice.failed);
  });

  test('instalação que falha avisa', () async {
    final updater = FakeAppUpdater(status: UpdateStatus.downloaded)
      ..installOk = false;
    final controller = UpdateController(updater: updater);
    await controller.refresh();

    await controller.install();

    expect(controller.notice, UpdateNotice.failed);
  });

  test('"agora não" não consulta a loja de novo', () async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final controller = UpdateController(updater: updater);
    await controller.refresh();

    controller.dismiss();
    await controller.refresh();

    expect(controller.notice, UpdateNotice.none);
    expect(updater.checks, 1);
  });

  test('dispensar esconde o aviso, mas a versão nova continua', () async {
    final controller = UpdateController(
      updater: FakeAppUpdater(status: UpdateStatus.available),
    );
    expect(controller.hasUpdate, isFalse);

    await controller.refresh();
    controller.dismiss();

    expect(controller.notice, UpdateNotice.none);
    expect(controller.hasUpdate, isTrue);
  });

  test('durante o download não consulta a loja', () async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final controller = UpdateController(updater: updater);
    await controller.refresh();

    final download = controller.download();
    await controller.refresh();

    expect(updater.checks, 1);
    expect(controller.notice, UpdateNotice.downloading);
    updater.finishDownload(UpdateDownload.downloaded);
    await download;
  });

  test('sem pedido de download não há o que baixar nem instalar', () async {
    final updater = FakeAppUpdater();
    final controller = UpdateController(updater: updater);

    await controller.download();
    await controller.install();

    expect(updater.downloads, 0);
    expect(updater.installs, 0);
  });

  test('duas consultas seguidas viram uma só', () async {
    final pending = Completer<UpdateStatus>();
    final updater = FakeAppUpdater()..pendingCheck = pending;
    final controller = UpdateController(updater: updater);

    final first = controller.refresh();
    final second = controller.refresh();
    pending.complete(UpdateStatus.available);
    await first;
    await second;

    expect(updater.checks, 1);
    expect(controller.notice, UpdateNotice.available);
  });

  test('consulta que volta depois de dispensado não reabre o aviso', () async {
    final pending = Completer<UpdateStatus>();
    final controller = UpdateController(
      updater: FakeAppUpdater()..pendingCheck = pending,
    );

    final refresh = controller.refresh();
    controller.dismiss();
    pending.complete(UpdateStatus.available);
    await refresh;

    expect(controller.notice, UpdateNotice.none);
  });

  test('download que termina depois do dispose não quebra', () async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final controller = UpdateController(updater: updater);
    await controller.refresh();

    final download = controller.download();
    controller.dispose();
    updater.finishDownload(UpdateDownload.downloaded);

    await expectLater(download, completes);
  });
}
