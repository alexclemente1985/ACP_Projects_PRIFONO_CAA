import 'package:flutter/foundation.dart';

/// Modo de USO (padrão) ou de EDIÇÃO do app inteiro (ADR-033, E5-3).
///
/// Em uso, a pessoa só fala: tocar nos cards, montar frases. Criar, editar e
/// excluir (pranchas e cards) só em edição, que se liga segurando o cadeado (ou
/// tocando nele, com PIN) e se desliga sozinha quando o app vai para segundo
/// plano ou fica um tempo sem toques (E6-5). O app sempre abre em uso: este
/// estado NÃO é gravado.
///
/// Exceção (ADR-064): enquanto a câmera ou o seletor de fotos do sistema estão
/// abertos, o app vai para segundo plano SEM que a pessoa tenha saído da
/// edição; [runExternal] suspende o bloqueio nesse intervalo.
class EditModeController extends ChangeNotifier {
  EditModeController({
    DateTime Function()? clock,
    this.maxAwayTime = defaultMaxAwayTime,
  }) : _clock = clock ?? DateTime.now;

  /// Quanto tempo a câmera ou o seletor podem ficar abertos sem que a edição
  /// trave na volta (decisão do ADR-061, item 2). Passou disso, o app trava
  /// como se tivesse ficado em segundo plano.
  static const Duration defaultMaxAwayTime = Duration(minutes: 2);

  final DateTime Function() _clock;

  /// Tempo máximo fora do app numa chamada de [runExternal].
  final Duration maxAwayTime;

  bool _editing = false;
  bool _lastLockWasIdle = false;
  final _Activity _activity = _Activity();

  /// Quantas chamadas de [runExternal] estão em andamento.
  int _externalCalls = 0;
  DateTime? _externalSince;

  bool get isEditing => _editing;

  /// A câmera ou o seletor de fotos estão abertos agora (a edição não trava
  /// por segundo plano nem por inatividade).
  bool get isSuspended => _externalCalls > 0;

  /// A última vez que a edição travou foi por inatividade? Quem mostra o aviso
  /// ("Edição bloqueada por inatividade") consulta isto quando o estado muda.
  bool get lastLockWasIdle => _lastLockWasIdle;

  /// Avisa sempre que há atividade (toque, tecla, digitação) ENQUANTO se edita.
  /// O vigia de inatividade reinicia a contagem a cada aviso.
  Listenable get activity => _activity;

  /// Liga a edição. (Na E5-5 o PIN, se houver, é pedido ANTES de chamar isto.)
  void enter() {
    if (_editing) return;
    _editing = true;
    _lastLockWasIdle = false;
    notifyListeners();
  }

  /// Volta ao modo de uso (cadeado).
  void lock() => _lock(idle: false);

  /// Volta ao modo de uso porque o app deixou de ser visível. Ignorado
  /// enquanto a câmera ou o seletor de fotos estão abertos ([isSuspended]).
  void lockForBackground() {
    if (isSuspended) return;
    _lock(idle: false);
  }

  /// Volta ao modo de uso porque ficou tempo demais sem toques.
  void lockForInactivity() {
    if (isSuspended) return;
    _lock(idle: true);
  }

  /// Registra que a pessoa está mexendo no app. Fora da edição não faz nada: o
  /// modo de uso não tem contagem.
  void registerActivity() {
    if (!_editing) return;
    _activity.ping();
  }

  /// Roda [action], que abre a câmera ou o seletor de fotos do sistema, com o
  /// bloqueio da edição suspenso (ADR-064).
  ///
  /// Na volta, se passou mais de [maxAwayTime] a edição trava (e o editor de
  /// card fecha, sem salvar); se não, a contagem de inatividade recomeça. O
  /// resultado, ou o erro, de [action] chega a quem chamou de qualquer jeito.
  /// Fora da edição não há o que suspender: só roda [action].
  Future<T> runExternal<T>(Future<T> Function() action) async {
    if (!_editing) return action();
    _externalCalls++;
    _externalSince ??= _clock();
    // Para a contagem de inatividade já.
    _activity.ping();
    try {
      return await action();
    } finally {
      _externalCalls--;
      if (_externalCalls == 0) {
        final away = _clock().difference(_externalSince ?? _clock());
        _externalSince = null;
        if (away > maxAwayTime) {
          lock();
        } else {
          // Recomeça a contagem de inatividade (se ainda se edita).
          registerActivity();
        }
      }
    }
  }

  void _lock({required bool idle}) {
    if (!_editing) return;
    _editing = false;
    _lastLockWasIdle = idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _activity.dispose();
    super.dispose();
  }
}

/// Canal só de "aconteceu algo" (sem estado), para [EditModeController.activity].
class _Activity extends ChangeNotifier {
  void ping() => notifyListeners();
}
