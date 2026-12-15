/// O que a loja diz sobre uma versão nova do app (ADR-073).
enum UpdateStatus {
  /// Não há nada a oferecer (ou não deu para perguntar).
  none,

  /// Há versão nova e ela pode ser baixada com o app em uso.
  available,

  /// O download está em andamento.
  downloading,

  /// Já foi baixada: falta reiniciar o app.
  downloaded,
}

/// Como terminou o pedido de download.
enum UpdateDownload { downloaded, declined, failed }

/// A atualização do app pela loja. A interface existe para os testes não
/// dependerem do Google Play. Nenhum método lança: o aviso é um extra e nunca
/// pode atrapalhar o uso.
abstract interface class AppUpdater {
  /// Pergunta se há versão nova. Sem Play, sem rede ou em outra plataforma,
  /// responde [UpdateStatus.none].
  Future<UpdateStatus> check();

  /// Abre a pergunta do Google Play e, se aceita, baixa. Só termina quando o
  /// download acaba (ou é recusado). Exige um [check] antes.
  Future<UpdateDownload> download();

  /// Instala o que foi baixado: o sistema fecha e reabre o app. `false` se não
  /// deu certo. Quando dá certo, a resposta pode nunca chegar.
  Future<bool> install();
}
