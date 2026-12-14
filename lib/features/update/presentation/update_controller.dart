import 'package:flutter/foundation.dart';
import 'package:prifono_caa/features/update/data/silent_app_updater.dart';
import 'package:prifono_caa/features/update/domain/app_updater.dart';

/// O que a faixa de atualização mostra.
enum UpdateNotice { none, available, downloading, ready, failed }

/// Estado do aviso de atualização (ADR-073). Vive no `AppScope` para o
/// download continuar valendo quando a pessoa sai da tela ou da edição.
///
/// "Agora não" vale até o app ser fechado: nada é gravado.
class UpdateController extends ChangeNotifier {
  UpdateController({this._updater = const SilentAppUpdater()});

  final AppUpdater _updater;

  UpdateNotice _notice = UpdateNotice.none;
  bool _dismissed = false;
  bool _checking = false;
  bool _downloading = false;
  bool _disposed = false;

  /// Muda a cada troca de estado: uma consulta que começou antes e voltou
  /// depois é descartada.
  int _revision = 0;

  UpdateNotice get notice => _dismissed ? UpdateNotice.none : _notice;

  /// Há versão nova por instalar, mesmo depois de "Agora não" ou "Depois".
  /// É o que o ícone do cabeçalho mostra no modo de uso (ADR-075).
  bool get hasUpdate => _notice != UpdateNotice.none;

  /// Pergunta à loja o estado atual. Chamado ao abrir o app, ao voltar a ele
  /// e ao entrar no modo de edição. Durante o download não pergunta: a volta
  /// da janela da Play não pode trocar "Baixando" por "Atualizar".
  Future<void> refresh() async {
    if (_dismissed || _checking || _downloading) return;
    _checking = true;
    final revision = _revision;
    final status = await _updater.check();
    _checking = false;
    if (revision != _revision) return;
    _show(
      switch (status) {
        UpdateStatus.none => UpdateNotice.none,
        UpdateStatus.available => UpdateNotice.available,
        UpdateStatus.downloading => UpdateNotice.downloading,
        UpdateStatus.downloaded => UpdateNotice.ready,
      },
    );
  }

  Future<void> download() async {
    if (notice != UpdateNotice.available) return;
    _show(UpdateNotice.downloading);
    _downloading = true;
    final result = await _updater.download();
    _downloading = false;
    switch (result) {
      case UpdateDownload.downloaded:
        _show(UpdateNotice.ready);
      case UpdateDownload.declined:
        dismiss();
      case UpdateDownload.failed:
        _show(UpdateNotice.failed);
    }
  }

  /// Reinicia o app com a versão nova.
  Future<void> install() async {
    if (notice != UpdateNotice.ready) return;
    if (!await _updater.install()) _show(UpdateNotice.failed);
  }

  /// Esconde o aviso até o app ser fechado.
  void dismiss() {
    if (_disposed || _dismissed) return;
    _dismissed = true;
    _revision++;
    notifyListeners();
  }

  void _show(UpdateNotice notice) {
    if (_disposed || notice == _notice) return;
    _notice = notice;
    _revision++;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
