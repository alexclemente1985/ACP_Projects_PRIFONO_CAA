import 'package:flutter/material.dart';
import 'package:prifono_caa/features/pin/domain/pin.dart';
import 'package:prifono_caa/features/settings/data/in_memory_settings_repository.dart';
import 'package:prifono_caa/features/settings/domain/app_language.dart';
import 'package:prifono_caa/features/settings/domain/edit_idle_timeout.dart';
import 'package:prifono_caa/features/settings/domain/settings_repository.dart';

/// Configurações do app. Tema e idioma atualizam a tela primeiro (otimista) e
/// gravam depois; o PIN só vale depois de gravado (ADR-040).
class SettingsController extends ChangeNotifier {
  /// [defaultLanguage] vale quando nada foi gravado. O `main.dart` passa
  /// [AppLanguage.system] (segue o aparelho, ADR-034); o padrão em português
  /// mantém os testes de widget estáveis, independentes do idioma da máquina.
  /// [deviceLocales] são os idiomas preferidos do aparelho, do mais para o
  /// menos preferido (o `main.dart` informa os reais; depois o app avisa as
  /// mudanças por [deviceLocalesChanged]). Sem informar, vale inglês.
  SettingsController({
    SettingsRepository? repository,
    this.defaultLanguage = AppLanguage.portuguese,
    List<Locale>? deviceLocales,
    this.showTutorialOnFirstRun = false,
  })  : _repository = repository ?? InMemorySettingsRepository(),
        _language = defaultLanguage,
        _deviceLocales = deviceLocales ?? const [Locale('en')];

  static const String themeModeKey = 'theme_mode';

  /// Idioma escolhido: system, portuguese, spanish ou english.
  static const String languageKey = 'app_language';

  /// PIN do modo de edição em texto (4 dígitos). Vazio = sem PIN.
  static const String editPinKey = 'edit_pin';

  /// Minutos sem toque até a edição travar sozinha (0 = desligado; E6-5).
  static const String editIdleMinutesKey = 'edit_idle_minutes';

  /// Barra de frase em largura total no celular: 'true' ou 'false' (ADR-062).
  static const String sentenceBarFullWidthKey = 'sentence_bar_full_width';

  /// O aviso da primeira foto (guardar o arquivo fora do aparelho) já foi
  /// mostrado: 'true' ou ausente (ADR-064).
  static const String photoNoticeSeenKey = 'photo_notice_seen';

  /// Id do perfil em uso (ADR-069). Ausente = o primeiro.
  static const String currentProfileKey = 'current_profile_id';

  /// O tutorial já foi visto (ou pulado): 'true' ou ausente (ADR-069). Quem
  /// atualiza da 1.0.x não tem a chave e vê o tutorial uma vez.
  static const String tutorialSeenKey = 'tutorial_seen';

  /// O tutorial aparece sozinho na primeira abertura (ADR-069). Só o
  /// `main.dart` liga: os testes que abrem o app inteiro seguem direto para a
  /// lista de pranchas.
  final bool showTutorialOnFirstRun;

  final SettingsRepository _repository;
  final AppLanguage defaultLanguage;
  ThemeMode _themeMode = ThemeMode.system;
  String? _pin;
  int _editIdleMinutes = EditIdleTimeout.defaultMinutes;
  bool _sentenceBarFullWidth = true;
  bool _photoNoticeSeen = false;
  int? _currentProfileId;
  bool _tutorialSeen = false;
  AppLanguage _language;
  List<Locale> _deviceLocales;

  ThemeMode get themeMode => _themeMode;

  /// A ESCOLHA da pessoa (pode ser o Automático).
  AppLanguage get language => _language;

  /// O idioma em uso agora, nunca o Automático: segue o aparelho quando a
  /// escolha é [AppLanguage.system]. Textos, busca e voz leem este valor.
  AppLanguage get effectiveLanguage => _language == AppLanguage.system
      ? AppLanguage.fromLocales(_deviceLocales)
      : _language;

  /// O modo de edição pede PIN?
  bool get hasPin => _pin != null;

  /// Minutos sem toque até a edição travar sozinha; 0 = nunca.
  int get editIdleMinutes => _editIdleMinutes;

  /// O mesmo valor como tempo de espera; `null` = o bloqueio está desligado.
  Duration? get editIdleTimeout => EditIdleTimeout.toDuration(_editIdleMinutes);

  /// No celular em pé, a frase ocupa a largura toda? Ligado por padrão.
  bool get sentenceBarFullWidth => _sentenceBarFullWidth;

  /// A pessoa já viu o aviso da primeira foto? Ele aparece uma vez só.
  bool get photoNoticeSeen => _photoNoticeSeen;

  /// O perfil que estava em uso, como foi gravado; `null` = nada gravado.
  /// Quem confere se ele ainda existe é o `ProfilesController`.
  int? get currentProfileId => _currentProfileId;

  /// O tutorial deve abrir agora, na abertura do app?
  bool get shouldShowTutorial => showTutorialOnFirstRun && !_tutorialSeen;

  /// Carrega as preferências salvas. Chamar uma vez, antes do primeiro frame.
  Future<void> load() async {
    final stored = await _repository.read(themeModeKey);
    // Valor desconhecido ou corrompido cai no padrão, nunca quebra o app.
    final loaded = ThemeMode.values.asNameMap()[stored] ?? ThemeMode.system;
    // PIN gravado errado vale como "sem PIN": melhor não travar a pessoa fora
    // do próprio app.
    final storedPin = await _repository.read(editPinKey);
    final loadedPin = PinRules.isValid(storedPin) ? storedPin : null;
    final loadedLanguage = AppLanguage.fromStorage(
          await _repository.read(languageKey),
        ) ??
        defaultLanguage;
    final loadedIdle = EditIdleTimeout.fromStorage(
      await _repository.read(editIdleMinutesKey),
    );
    // Só o 'false' gravado desliga: qualquer outra coisa vale o padrão.
    final loadedFullWidth =
        await _repository.read(sentenceBarFullWidthKey) != 'false';
    // Só o 'true' gravado vale como "já viu".
    final loadedPhotoNotice =
        await _repository.read(photoNoticeSeenKey) == 'true';
    // Antes da comparação: nenhuma tela mostra estes valores.
    _currentProfileId = int.tryParse(
      await _repository.read(currentProfileKey) ?? '',
    );
    _tutorialSeen = await _repository.read(tutorialSeenKey) == 'true';
    if (loaded == _themeMode &&
        loadedPin == _pin &&
        loadedLanguage == _language &&
        loadedIdle == _editIdleMinutes &&
        loadedFullWidth == _sentenceBarFullWidth &&
        loadedPhotoNotice == _photoNoticeSeen) {
      return;
    }
    _themeMode = loaded;
    _pin = loadedPin;
    _language = loadedLanguage;
    _editIdleMinutes = loadedIdle;
    _sentenceBarFullWidth = loadedFullWidth;
    _photoNoticeSeen = loadedPhotoNotice;
    notifyListeners();
  }

  /// Anota que o aviso da primeira foto foi mostrado. Vale já e grava depois:
  /// se não gravar, o aviso volta na próxima abertura do app, o que é
  /// inofensivo. Nenhuma tela mostra este valor, então ninguém é avisado.
  Future<void> markPhotoNoticeSeen() async {
    if (_photoNoticeSeen) return;
    _photoNoticeSeen = true;
    try {
      await _repository.write(photoNoticeSeenKey, 'true');
    } on Exception catch (error) {
      debugPrint('Falha ao salvar o aviso das fotos: $error');
    }
  }

  /// Anota que o tutorial foi visto ou pulado. Vale já e grava depois: se não
  /// gravar, ele volta na próxima abertura, o que é inofensivo.
  Future<void> markTutorialSeen() async {
    if (_tutorialSeen) return;
    _tutorialSeen = true;
    try {
      await _repository.write(tutorialSeenKey, 'true');
    } on Exception catch (error) {
      debugPrint('Falha ao salvar que o tutorial foi visto: $error');
    }
  }

  /// Grava o perfil em uso. Não avisa ninguém: quem mostra o perfil é o
  /// `ProfilesController`.
  Future<void> setCurrentProfileId(int id) async {
    _currentProfileId = id;
    await _repository.write(currentProfileKey, id.toString());
  }

  /// Atualiza a tela primeiro e grava depois, como o tema.
  Future<void> setSentenceBarFullWidth(bool enabled) async {
    if (enabled == _sentenceBarFullWidth) return;
    _sentenceBarFullWidth = enabled;
    notifyListeners();
    try {
      await _repository.write(sentenceBarFullWidthKey, enabled.toString());
    } on Exception catch (error) {
      debugPrint('Falha ao salvar o layout da barra de frase: $error');
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (language == _language) return;
    _language = language;
    notifyListeners();
    try {
      await _repository.write(languageKey, language.storageValue);
    } on Exception catch (error) {
      // Mesma regra do tema: a escolha vale nesta sessão mesmo sem gravar.
      debugPrint('Falha ao salvar o idioma: $error');
    }
  }

  /// O aparelho mudou de idioma com o app aberto. Só notifica se isso muda o
  /// idioma em uso (escolha Automático e outro idioma traduzido).
  void deviceLocalesChanged(List<Locale> locales) {
    final before = effectiveLanguage;
    _deviceLocales = List.unmodifiable(locales);
    if (effectiveLanguage != before) notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return; // não notifica sem mudança real
    _themeMode = mode;
    notifyListeners();
    try {
      await _repository.write(themeModeKey, mode.name);
    } on Exception catch (error) {
      // Não conseguir salvar uma preferência não pode derrubar o app.
      debugPrint('Falha ao salvar o tema: $error');
    }
  }

  /// Escolhe em quantos minutos sem toque a edição trava sozinha (0 = nunca).
  /// Atualiza a tela primeiro e grava depois, como o tema (E6-5).
  Future<void> setEditIdleMinutes(int minutes) async {
    if (!EditIdleTimeout.options.contains(minutes)) {
      throw ArgumentError.value(minutes, 'minutes', 'fora das opções');
    }
    if (minutes == _editIdleMinutes) return;
    _editIdleMinutes = minutes;
    notifyListeners();
    try {
      await _repository.write(editIdleMinutesKey, minutes.toString());
    } on Exception catch (error) {
      debugPrint('Falha ao salvar o bloqueio por inatividade: $error');
    }
  }

  /// O [entered] é o PIN? Sem PIN ligado, nada confere.
  bool checkPin(String entered) => _pin != null && entered == _pin;

  /// Liga (ou troca) o PIN. Só passa a valer depois de gravado: se a gravação
  /// falhar, a exceção sobe e o PIN anterior continua valendo.
  Future<void> setPin(String pin) async {
    if (!PinRules.isValid(pin)) {
      throw ArgumentError.value(pin, 'pin', 'deve ter exatamente 4 dígitos');
    }
    await _repository.write(editPinKey, pin);
    _pin = pin;
    notifyListeners();
  }

  /// Desliga o PIN. Mesma regra de [setPin]: falhou ao gravar, continua ligado.
  Future<void> clearPin() async {
    if (_pin == null) return;
    await _repository.write(editPinKey, '');
    _pin = null;
    notifyListeners();
  }
}
