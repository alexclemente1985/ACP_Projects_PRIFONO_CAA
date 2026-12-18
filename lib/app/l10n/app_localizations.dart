import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @appName.
  ///
  /// In pt, this message translates to:
  /// **'Privox'**
  String get appName;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get commonRetry;

  /// No description provided for @themeSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get themeSectionTitle;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @languageSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageSectionTitle;

  /// No description provided for @languageAutomatic.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get languageAutomatic;

  /// No description provided for @languageHelp.
  ///
  /// In pt, this message translates to:
  /// **'O idioma vale para o app, para a busca de pictogramas e para a voz.'**
  String get languageHelp;

  /// No description provided for @creditsButton.
  ///
  /// In pt, this message translates to:
  /// **'Sobre e créditos'**
  String get creditsButton;

  /// No description provided for @settingsVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version} ({build})'**
  String settingsVersion(String version, int build);

  /// No description provided for @boardsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pranchas'**
  String get boardsTitle;

  /// No description provided for @boardsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma prancha ainda'**
  String get boardsEmptyTitle;

  /// No description provided for @boardsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Crie a sua primeira prancha de comunicação.'**
  String get boardsEmptyMessage;

  /// No description provided for @boardsEmptyAction.
  ///
  /// In pt, this message translates to:
  /// **'Criar primeira prancha'**
  String get boardsEmptyAction;

  /// No description provided for @boardsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as pranchas.'**
  String get boardsLoadError;

  /// No description provided for @boardNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova prancha'**
  String get boardNew;

  /// No description provided for @boardEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get boardEdit;

  /// No description provided for @boardDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get boardDelete;

  /// No description provided for @boardMoreOptions.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções'**
  String get boardMoreOptions;

  /// No description provided for @boardGridSummary.
  ///
  /// In pt, this message translates to:
  /// **'{columns, plural, =1{1 coluna} other{{columns} colunas}} × {rows, plural, =1{1 linha} other{{rows} linhas}}'**
  String boardGridSummary(int columns, int rows);

  /// No description provided for @boardActionFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir a ação. Tente novamente.'**
  String get boardActionFailed;

  /// No description provided for @boardGridTooSmall.
  ///
  /// In pt, this message translates to:
  /// **'Remova {count, plural, =1{1 card} other{{count} cards}} antes de reduzir a grade.'**
  String boardGridTooSmall(int count);

  /// No description provided for @boardEmptyHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque no + para adicionar o primeiro card.'**
  String get boardEmptyHint;

  /// No description provided for @boardFull.
  ///
  /// In pt, this message translates to:
  /// **'Prancha cheia: {count, plural, =1{a única posição está ocupada} other{todas as {count} posições estão ocupadas}}. Aumente a grade ou libere posições para adicionar mais.'**
  String boardFull(int count);

  /// No description provided for @boardCardsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os cards.'**
  String get boardCardsLoadError;

  /// No description provided for @cardAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar card'**
  String get cardAdd;

  /// No description provided for @cardAddAt.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar card na linha {row}, coluna {column}'**
  String cardAddAt(int row, int column);

  /// No description provided for @cardEditorNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo card'**
  String get cardEditorNewTitle;

  /// No description provided for @cardEditorEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar card'**
  String get cardEditorEditTitle;

  /// No description provided for @cardLabelLabel.
  ///
  /// In pt, this message translates to:
  /// **'Texto do card'**
  String get cardLabelLabel;

  /// No description provided for @cardLabelRequired.
  ///
  /// In pt, this message translates to:
  /// **'Escreva o texto do card.'**
  String get cardLabelRequired;

  /// No description provided for @cardSpeechLabel.
  ///
  /// In pt, this message translates to:
  /// **'Texto falado (opcional)'**
  String get cardSpeechLabel;

  /// No description provided for @cardSpeechHelper.
  ///
  /// In pt, this message translates to:
  /// **'Se ficar vazio, o app fala o texto do card.'**
  String get cardSpeechHelper;

  /// No description provided for @cardSaving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando…'**
  String get cardSaving;

  /// No description provided for @cardSymbolChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher pictograma'**
  String get cardSymbolChoose;

  /// No description provided for @cardSymbolChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar pictograma'**
  String get cardSymbolChange;

  /// No description provided for @cardSymbolRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover pictograma'**
  String get cardSymbolRemove;

  /// No description provided for @cardSymbolDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando o pictograma…'**
  String get cardSymbolDownloading;

  /// No description provided for @cardSymbolFailedHint.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo ou remova o pictograma para salvar só com texto.'**
  String get cardSymbolFailedHint;

  /// No description provided for @cardClassSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Classe gramatical'**
  String get cardClassSectionTitle;

  /// No description provided for @cardClassHelper.
  ///
  /// In pt, this message translates to:
  /// **'A cor do card segue a Chave de Fitzgerald. Escolha a classe da palavra.'**
  String get cardClassHelper;

  /// No description provided for @wordClassNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma'**
  String get wordClassNone;

  /// No description provided for @wordClassPronoun.
  ///
  /// In pt, this message translates to:
  /// **'Pronome'**
  String get wordClassPronoun;

  /// No description provided for @wordClassVerb.
  ///
  /// In pt, this message translates to:
  /// **'Verbo'**
  String get wordClassVerb;

  /// No description provided for @wordClassNoun.
  ///
  /// In pt, this message translates to:
  /// **'Substantivo'**
  String get wordClassNoun;

  /// No description provided for @wordClassAdjective.
  ///
  /// In pt, this message translates to:
  /// **'Adjetivo'**
  String get wordClassAdjective;

  /// No description provided for @wordClassPreposition.
  ///
  /// In pt, this message translates to:
  /// **'Preposição ou palavra social'**
  String get wordClassPreposition;

  /// No description provided for @wordClassQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta'**
  String get wordClassQuestion;

  /// No description provided for @wordClassNegation.
  ///
  /// In pt, this message translates to:
  /// **'Negação ou urgência'**
  String get wordClassNegation;

  /// No description provided for @wordClassAdverb.
  ///
  /// In pt, this message translates to:
  /// **'Advérbio'**
  String get wordClassAdverb;

  /// No description provided for @wordClassConjunction.
  ///
  /// In pt, this message translates to:
  /// **'Conjunção'**
  String get wordClassConjunction;

  /// No description provided for @wordClassDeterminer.
  ///
  /// In pt, this message translates to:
  /// **'Determinante'**
  String get wordClassDeterminer;

  /// No description provided for @cardDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir card'**
  String get cardDelete;

  /// No description provided for @cardDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir card?'**
  String get cardDeleteTitle;

  /// No description provided for @cardDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'O card “{label}” será excluído. Isso não pode ser desfeito.'**
  String cardDeleteMessage(String label);

  /// No description provided for @boardFormNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova prancha'**
  String get boardFormNewTitle;

  /// No description provided for @boardFormEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar prancha'**
  String get boardFormEditTitle;

  /// No description provided for @boardFormNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da prancha'**
  String get boardFormNameLabel;

  /// No description provided for @boardFormNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome à prancha.'**
  String get boardFormNameRequired;

  /// No description provided for @boardFormColumns.
  ///
  /// In pt, this message translates to:
  /// **'Colunas'**
  String get boardFormColumns;

  /// No description provided for @boardFormRows.
  ///
  /// In pt, this message translates to:
  /// **'Linhas'**
  String get boardFormRows;

  /// No description provided for @boardColumnsDecrease.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir colunas'**
  String get boardColumnsDecrease;

  /// No description provided for @boardColumnsIncrease.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar colunas'**
  String get boardColumnsIncrease;

  /// No description provided for @boardRowsDecrease.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir linhas'**
  String get boardRowsDecrease;

  /// No description provided for @boardRowsIncrease.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar linhas'**
  String get boardRowsIncrease;

  /// No description provided for @boardFormShrinkBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Há {count, plural, =1{1 card} other{{count} cards}} na última coluna ou linha. Para reduzir mais a grade, esvazie esse espaço antes.'**
  String boardFormShrinkBlocked(int count);

  /// No description provided for @boardDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir prancha?'**
  String get boardDeleteTitle;

  /// No description provided for @boardDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'A prancha “{name}” e todos os seus cards serão excluídos. Isso não pode ser desfeito.'**
  String boardDeleteMessage(String name);

  /// No description provided for @searchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Buscar pictogramas'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Digite uma palavra'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get searchClear;

  /// No description provided for @searchLoading.
  ///
  /// In pt, this message translates to:
  /// **'Buscando'**
  String get searchLoading;

  /// No description provided for @searchIdleMessage.
  ///
  /// In pt, this message translates to:
  /// **'Digite uma palavra para buscar pictogramas.'**
  String get searchIdleMessage;

  /// No description provided for @searchEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pictograma encontrado para “{query}”.'**
  String searchEmptyMessage(String query);

  /// No description provided for @searchErrorOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet. Verifique a rede e tente de novo.'**
  String get searchErrorOffline;

  /// No description provided for @searchErrorTimeout.
  ///
  /// In pt, this message translates to:
  /// **'A busca demorou demais. Tente novamente.'**
  String get searchErrorTimeout;

  /// No description provided for @searchErrorServer.
  ///
  /// In pt, this message translates to:
  /// **'O serviço de pictogramas está indisponível no momento.'**
  String get searchErrorServer;

  /// No description provided for @searchErrorGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ler a resposta do serviço de pictogramas.'**
  String get searchErrorGeneric;

  /// No description provided for @searchRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get searchRetry;

  /// No description provided for @imageUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Imagem indisponível'**
  String get imageUnavailable;

  /// No description provided for @speechVoiceMissing.
  ///
  /// In pt, this message translates to:
  /// **'Não há voz em português do Brasil neste aparelho. Instale uma nos ajustes de voz do aparelho.'**
  String get speechVoiceMissing;

  /// No description provided for @speechFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível falar agora. Tente de novo.'**
  String get speechFailed;

  /// No description provided for @attributionShort.
  ///
  /// In pt, this message translates to:
  /// **'Pictogramas: ARASAAC (Governo de Aragão), licença CC BY-NC-SA. Toque para ver os créditos.'**
  String get attributionShort;

  /// No description provided for @creditsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sobre e créditos'**
  String get creditsTitle;

  /// No description provided for @creditsArasaacTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pictogramas'**
  String get creditsArasaacTitle;

  /// No description provided for @creditsArasaacBody.
  ///
  /// In pt, this message translates to:
  /// **'Os símbolos pictográficos utilizados são de propriedade do Governo de Aragão e foram criados por Sergio Palao para o ARASAAC (https://arasaac.org), que os distribui sob licença Creative Commons (BY-NC-SA).'**
  String get creditsArasaacBody;

  /// No description provided for @creditsArasaacTerms.
  ///
  /// In pt, this message translates to:
  /// **'Os pictogramas são para uso não comercial. Ao compartilhar pictogramas ou pranchas feitas com eles, mantenha a atribuição ao ARASAAC e use a mesma licença (CC BY-NC-SA).'**
  String get creditsArasaacTerms;

  /// No description provided for @creditsPrivacyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade da busca'**
  String get creditsPrivacyTitle;

  /// No description provided for @creditsPrivacyBody.
  ///
  /// In pt, this message translates to:
  /// **'Ao buscar pictogramas, a palavra digitada e o endereço IP do aparelho são enviados aos servidores do ARASAAC. O app não envia dados pessoais nem usa conta. Os pictogramas que você escolhe ficam salvos no aparelho para funcionar sem internet.'**
  String get creditsPrivacyBody;

  /// No description provided for @aboutTagline.
  ///
  /// In pt, this message translates to:
  /// **'Pranchas de comunicação gratuitas, sem conta e sem anúncios.'**
  String get aboutTagline;

  /// No description provided for @aboutMakersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem faz o Privox'**
  String get aboutMakersTitle;

  /// No description provided for @aboutMadeBy.
  ///
  /// In pt, this message translates to:
  /// **'Desenvolvido por ACP Projects ({url}).'**
  String aboutMadeBy(String url);

  /// No description provided for @aboutClinic.
  ///
  /// In pt, this message translates to:
  /// **'Em parceria com o consultório PRIFONO, da fonoaudióloga Priscilla de Sá CRFa 1-16134 ({url}).'**
  String aboutClinic(String url);

  /// No description provided for @aboutPolicyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get aboutPolicyTitle;

  /// No description provided for @aboutPolicyBody.
  ///
  /// In pt, this message translates to:
  /// **'A política de privacidade completa fica neste endereço:'**
  String get aboutPolicyBody;

  /// No description provided for @sentenceBarLabel.
  ///
  /// In pt, this message translates to:
  /// **'Frase'**
  String get sentenceBarLabel;

  /// No description provided for @sentenceHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque nos cards para montar uma frase.'**
  String get sentenceHint;

  /// No description provided for @sentenceSpeak.
  ///
  /// In pt, this message translates to:
  /// **'Falar a frase'**
  String get sentenceSpeak;

  /// No description provided for @sentenceDeleteLast.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a última palavra'**
  String get sentenceDeleteLast;

  /// No description provided for @sentenceClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar a frase'**
  String get sentenceClear;

  /// No description provided for @editLockEnter.
  ///
  /// In pt, this message translates to:
  /// **'Entrar no modo de edição. Segure para destravar.'**
  String get editLockEnter;

  /// No description provided for @editLockLeave.
  ///
  /// In pt, this message translates to:
  /// **'Sair do modo de edição'**
  String get editLockLeave;

  /// No description provided for @editLockHoldHint.
  ///
  /// In pt, this message translates to:
  /// **'Segure o cadeado por 1,5 segundo para editar.'**
  String get editLockHoldHint;

  /// No description provided for @editModeHint.
  ///
  /// In pt, this message translates to:
  /// **'Modo de edição: toque num card para editar.'**
  String get editModeHint;

  /// No description provided for @boardEmptyUseHint.
  ///
  /// In pt, this message translates to:
  /// **'Esta prancha está vazia. Segure o cadeado por 1,5 segundo para adicionar cards.'**
  String get boardEmptyUseHint;

  /// No description provided for @cardLinkTitle.
  ///
  /// In pt, this message translates to:
  /// **'Abrir outra prancha ao tocar'**
  String get cardLinkTitle;

  /// No description provided for @cardLinkNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma (o card só fala)'**
  String get cardLinkNone;

  /// No description provided for @cardLinkEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Crie outra prancha para poder ligar este card a ela.'**
  String get cardLinkEmpty;

  /// No description provided for @cardOpensBoardHint.
  ///
  /// In pt, this message translates to:
  /// **'Abre outra prancha'**
  String get cardOpensBoardHint;

  /// No description provided for @sentenceChipHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para remover ou mover. Segure e arraste para reorganizar.'**
  String get sentenceChipHint;

  /// No description provided for @sentenceChipUntitled.
  ///
  /// In pt, this message translates to:
  /// **'Palavra sem texto'**
  String get sentenceChipUntitled;

  /// No description provided for @sentenceRemoveWord.
  ///
  /// In pt, this message translates to:
  /// **'Remover da frase'**
  String get sentenceRemoveWord;

  /// No description provided for @sentenceMoveLeft.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a esquerda'**
  String get sentenceMoveLeft;

  /// No description provided for @sentenceMoveRight.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a direita'**
  String get sentenceMoveRight;

  /// No description provided for @pinSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Proteção da edição'**
  String get pinSectionTitle;

  /// No description provided for @pinSectionHelp.
  ///
  /// In pt, this message translates to:
  /// **'Com PIN, entrar no modo de edição exige digitar 4 números. Isso impede que crianças alterem as pranchas.'**
  String get pinSectionHelp;

  /// No description provided for @pinSwitchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pedir PIN para editar'**
  String get pinSwitchTitle;

  /// No description provided for @pinOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado'**
  String get pinOn;

  /// No description provided for @pinOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get pinOff;

  /// No description provided for @pinChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar PIN'**
  String get pinChange;

  /// No description provided for @pinEnterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Digite o PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinWrong.
  ///
  /// In pt, this message translates to:
  /// **'PIN incorreto. Tente de novo.'**
  String get pinWrong;

  /// No description provided for @pinForgot.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci o PIN'**
  String get pinForgot;

  /// No description provided for @pinSetupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um PIN de 4 números'**
  String get pinSetupTitle;

  /// No description provided for @pinSetupHelp.
  ///
  /// In pt, this message translates to:
  /// **'Anote o PIN em lugar seguro. Se esquecer, uma conta de multiplicar libera a edição.'**
  String get pinSetupHelp;

  /// No description provided for @pinConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Digite o PIN de novo'**
  String get pinConfirmTitle;

  /// No description provided for @pinMismatch.
  ///
  /// In pt, this message translates to:
  /// **'Os PINs não são iguais. Escolha de novo.'**
  String get pinMismatch;

  /// No description provided for @pinSaved.
  ///
  /// In pt, this message translates to:
  /// **'PIN ligado.'**
  String get pinSaved;

  /// No description provided for @pinChanged.
  ///
  /// In pt, this message translates to:
  /// **'PIN trocado.'**
  String get pinChanged;

  /// No description provided for @pinRemoved.
  ///
  /// In pt, this message translates to:
  /// **'PIN desligado.'**
  String get pinRemoved;

  /// No description provided for @pinSaveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o PIN. Tente de novo.'**
  String get pinSaveFailed;

  /// No description provided for @pinBackspace.
  ///
  /// In pt, this message translates to:
  /// **'Apagar o último número'**
  String get pinBackspace;

  /// No description provided for @pinDotsLabel.
  ///
  /// In pt, this message translates to:
  /// **'{filled} de {total} números digitados'**
  String pinDotsLabel(int filled, int total);

  /// No description provided for @pinForgotTitle.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci o PIN'**
  String get pinForgotTitle;

  /// No description provided for @pinForgotQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Para liberar a edição, resolva: quanto é {a} × {b}?'**
  String pinForgotQuestion(int a, int b);

  /// No description provided for @pinForgotAnswer.
  ///
  /// In pt, this message translates to:
  /// **'Resposta'**
  String get pinForgotAnswer;

  /// No description provided for @pinForgotWrong.
  ///
  /// In pt, this message translates to:
  /// **'Resposta errada. Esta é outra conta.'**
  String get pinForgotWrong;

  /// No description provided for @pinForgotConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Liberar'**
  String get pinForgotConfirm;

  /// No description provided for @commonLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando'**
  String get commonLoading;

  /// No description provided for @editLockTapHint.
  ///
  /// In pt, this message translates to:
  /// **'ver como destravar'**
  String get editLockTapHint;

  /// No description provided for @editLockLongPressHint.
  ///
  /// In pt, this message translates to:
  /// **'destravar a edição'**
  String get editLockLongPressHint;

  /// No description provided for @editModeOnAnnounce.
  ///
  /// In pt, this message translates to:
  /// **'Modo de edição ativado.'**
  String get editModeOnAnnounce;

  /// No description provided for @editModeOffAnnounce.
  ///
  /// In pt, this message translates to:
  /// **'Modo de edição desativado.'**
  String get editModeOffAnnounce;

  /// No description provided for @boardMoreOptionsFor.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções de {name}'**
  String boardMoreOptionsFor(String name);

  /// No description provided for @splashSkipHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para pular a abertura.'**
  String get splashSkipHint;

  /// No description provided for @boardFormCellTooSmall.
  ///
  /// In pt, this message translates to:
  /// **'Neste aparelho, com mais de {max, plural, =1{1 coluna} other{{max} colunas}} os cards ficam pequenos demais para tocar com facilidade. Considere usar menos colunas.'**
  String boardFormCellTooSmall(int max);

  /// No description provided for @editIdleSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio automático da edição'**
  String get editIdleSectionTitle;

  /// No description provided for @editIdleHelp.
  ///
  /// In pt, this message translates to:
  /// **'Depois de ficar esse tempo sem tocar na tela, o modo de edição trava sozinho e o app volta ao modo de uso.'**
  String get editIdleHelp;

  /// No description provided for @editIdleOff.
  ///
  /// In pt, this message translates to:
  /// **'Nunca'**
  String get editIdleOff;

  /// No description provided for @editIdleMinutes.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String editIdleMinutes(int minutes);

  /// No description provided for @editIdleLockedNotice.
  ///
  /// In pt, this message translates to:
  /// **'Edição bloqueada por inatividade.'**
  String get editIdleLockedNotice;

  /// No description provided for @cardMove.
  ///
  /// In pt, this message translates to:
  /// **'Mover…'**
  String get cardMove;

  /// No description provided for @cardMoveTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mover card'**
  String get cardMoveTitle;

  /// No description provided for @cardMoveRowOf.
  ///
  /// In pt, this message translates to:
  /// **'Linha {row} de {total}'**
  String cardMoveRowOf(int row, int total);

  /// No description provided for @cardMoveColumnOf.
  ///
  /// In pt, this message translates to:
  /// **'Coluna {column} de {total}'**
  String cardMoveColumnOf(int column, int total);

  /// No description provided for @cardMoveRowPrev.
  ///
  /// In pt, this message translates to:
  /// **'Linha anterior (para cima)'**
  String get cardMoveRowPrev;

  /// No description provided for @cardMoveRowNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima linha (para baixo)'**
  String get cardMoveRowNext;

  /// No description provided for @cardMoveColumnPrev.
  ///
  /// In pt, this message translates to:
  /// **'Coluna anterior (para a esquerda)'**
  String get cardMoveColumnPrev;

  /// No description provided for @cardMoveColumnNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima coluna (para a direita)'**
  String get cardMoveColumnNext;

  /// No description provided for @cardMoveWillMove.
  ///
  /// In pt, this message translates to:
  /// **'Vai para a linha {row}, coluna {column}.'**
  String cardMoveWillMove(int row, int column);

  /// No description provided for @cardMoveWillSwap.
  ///
  /// In pt, this message translates to:
  /// **'Troca de lugar com “{label}”.'**
  String cardMoveWillSwap(String label);

  /// No description provided for @cardMoveBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Não cabe aí.'**
  String get cardMoveBlocked;

  /// No description provided for @cardMoveUnchanged.
  ///
  /// In pt, this message translates to:
  /// **'Já está nesta posição.'**
  String get cardMoveUnchanged;

  /// No description provided for @cardMoveConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Mover'**
  String get cardMoveConfirm;

  /// No description provided for @cardMoveDone.
  ///
  /// In pt, this message translates to:
  /// **'Card movido.'**
  String get cardMoveDone;

  /// No description provided for @cardSwapDone.
  ///
  /// In pt, this message translates to:
  /// **'Cards trocados de lugar.'**
  String get cardSwapDone;

  /// No description provided for @cardSizeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho do card'**
  String get cardSizeTitle;

  /// No description provided for @cardSizeHelp.
  ///
  /// In pt, this message translates to:
  /// **'O card cresce para a direita e para baixo, só sobre posições em branco. O tamanho vale quando você salva.'**
  String get cardSizeHelp;

  /// No description provided for @cardSizeSummary.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho: {width} × {height} posições (largura × altura).'**
  String cardSizeSummary(int width, int height);

  /// No description provided for @cardSizeNoRoomRight.
  ///
  /// In pt, this message translates to:
  /// **'Não há espaço para crescer à direita.'**
  String get cardSizeNoRoomRight;

  /// No description provided for @cardSizeNoRoomBelow.
  ///
  /// In pt, this message translates to:
  /// **'Não há espaço para crescer para baixo.'**
  String get cardSizeNoRoomBelow;

  /// No description provided for @cardSizeWidthOf.
  ///
  /// In pt, this message translates to:
  /// **'Largura: {current} de {total}'**
  String cardSizeWidthOf(int current, int total);

  /// No description provided for @cardSizeHeightOf.
  ///
  /// In pt, this message translates to:
  /// **'Altura: {current} de {total}'**
  String cardSizeHeightOf(int current, int total);

  /// No description provided for @cardSizeWidthDecrease.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir a largura'**
  String get cardSizeWidthDecrease;

  /// No description provided for @cardSizeWidthIncrease.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar a largura'**
  String get cardSizeWidthIncrease;

  /// No description provided for @cardSizeHeightDecrease.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir a altura'**
  String get cardSizeHeightDecrease;

  /// No description provided for @cardSizeHeightIncrease.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar a altura'**
  String get cardSizeHeightIncrease;

  /// No description provided for @cardSizeNotFit.
  ///
  /// In pt, this message translates to:
  /// **'O tamanho escolhido não cabe mais. Ajuste e salve de novo.'**
  String get cardSizeNotFit;

  /// No description provided for @boardPrint.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir'**
  String get boardPrint;

  /// No description provided for @boardSharePdf.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar PDF'**
  String get boardSharePdf;

  /// No description provided for @pdfPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando o PDF…'**
  String get pdfPreparing;

  /// No description provided for @pdfEmptyBoard.
  ///
  /// In pt, this message translates to:
  /// **'Esta prancha ainda não tem cards. Adicione um card antes de gerar o PDF.'**
  String get pdfEmptyBoard;

  /// No description provided for @pdfFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o PDF. Tente novamente.'**
  String get pdfFailed;

  /// No description provided for @pdfMissingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Faltam pictogramas'**
  String get pdfMissingTitle;

  /// No description provided for @pdfMissingMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Não foi possível baixar 1 pictograma. Verifique a internet. Se continuar, esse card sairá sem a figura.} other{Não foi possível baixar {count} pictogramas. Verifique a internet. Se continuar, esses cards sairão sem as figuras.}}'**
  String pdfMissingMessage(int count);

  /// No description provided for @pdfMissingContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar mesmo assim'**
  String get pdfMissingContinue;

  /// No description provided for @creditsLicenses.
  ///
  /// In pt, this message translates to:
  /// **'Licenças'**
  String get creditsLicenses;

  /// No description provided for @boardExportFile.
  ///
  /// In pt, this message translates to:
  /// **'Exportar arquivo'**
  String get boardExportFile;

  /// No description provided for @boardFilesSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo de pranchas'**
  String get boardFilesSectionTitle;

  /// No description provided for @boardFilesExportAll.
  ///
  /// In pt, this message translates to:
  /// **'Exportar todas as pranchas'**
  String get boardFilesExportAll;

  /// No description provided for @boardFilesImport.
  ///
  /// In pt, this message translates to:
  /// **'Importar pranchas'**
  String get boardFilesImport;

  /// No description provided for @boardFileSaved.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Arquivo salvo com 1 prancha.} other{Arquivo salvo com {count} pranchas.}}'**
  String boardFileSaved(int count);

  /// No description provided for @boardFileNothingToExport.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há pranchas para exportar.'**
  String get boardFileNothingToExport;

  /// No description provided for @boardFileExportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o arquivo. Tente novamente.'**
  String get boardFileExportFailed;

  /// No description provided for @boardFileImporting.
  ///
  /// In pt, this message translates to:
  /// **'Importando as pranchas…'**
  String get boardFileImporting;

  /// No description provided for @boardFileImported.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 prancha importada.} other{{count} pranchas importadas.}}'**
  String boardFileImported(int count);

  /// No description provided for @boardFileInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Este arquivo não é um arquivo de pranchas do Privox ou está danificado.'**
  String get boardFileInvalid;

  /// No description provided for @boardFileNewer.
  ///
  /// In pt, this message translates to:
  /// **'Este arquivo foi criado por uma versão mais nova do Privox. Atualize o app.'**
  String get boardFileNewer;

  /// No description provided for @boardFileTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo é grande demais.'**
  String get boardFileTooLarge;

  /// No description provided for @boardFileImportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível importar. Nada foi alterado.'**
  String get boardFileImportFailed;

  /// No description provided for @boardFileMissingMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Não foi possível baixar 1 pictograma. Verifique a internet. Se importar assim mesmo, o card fica sem a figura; gerar o PDF da prancha com internet baixa o que faltar.} other{Não foi possível baixar {count} pictogramas. Verifique a internet. Se importar assim mesmo, os cards ficam sem as figuras; gerar o PDF da prancha com internet baixa o que faltar.}}'**
  String boardFileMissingMessage(int count);

  /// No description provided for @boardFileMissingContinue.
  ///
  /// In pt, this message translates to:
  /// **'Importar assim mesmo'**
  String get boardFileMissingContinue;

  /// No description provided for @sentenceSpeakShort.
  ///
  /// In pt, this message translates to:
  /// **'Falar'**
  String get sentenceSpeakShort;

  /// No description provided for @settingsSentenceBarSection.
  ///
  /// In pt, this message translates to:
  /// **'Barra de frase'**
  String get settingsSentenceBarSection;

  /// No description provided for @settingsSentenceBarFullWidth.
  ///
  /// In pt, this message translates to:
  /// **'Usar a largura toda da tela'**
  String get settingsSentenceBarFullWidth;

  /// No description provided for @settingsSentenceBarFullWidthHelp.
  ///
  /// In pt, this message translates to:
  /// **'No celular em pé, a frase ocupa uma linha inteira, com figuras maiores, e os botões ficam embaixo.'**
  String get settingsSentenceBarFullWidthHelp;

  /// No description provided for @cardImageSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Imagem'**
  String get cardImageSectionTitle;

  /// No description provided for @cardPhotoChoose.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get cardPhotoChoose;

  /// No description provided for @cardPhotoChange.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get cardPhotoChange;

  /// No description provided for @cardPhotoRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto'**
  String get cardPhotoRemove;

  /// No description provided for @cardPhotoSourceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Foto do card'**
  String get cardPhotoSourceTitle;

  /// No description provided for @cardPhotoTake.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get cardPhotoTake;

  /// No description provided for @cardPhotoGallery.
  ///
  /// In pt, this message translates to:
  /// **'Escolher da galeria'**
  String get cardPhotoGallery;

  /// No description provided for @cardPhotoProcessing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando a foto…'**
  String get cardPhotoProcessing;

  /// No description provided for @cardPhotoReady.
  ///
  /// In pt, this message translates to:
  /// **'Foto adicionada ao card.'**
  String get cardPhotoReady;

  /// No description provided for @photoErrorTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'Esta imagem é grande demais. Escolha outra.'**
  String get photoErrorTooLarge;

  /// No description provided for @photoErrorUnreadable.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ler esta imagem. Escolha outra.'**
  String get photoErrorUnreadable;

  /// No description provided for @photoErrorPickerFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a câmera ou a galeria. Tente de novo.'**
  String get photoErrorPickerFailed;

  /// No description provided for @photoErrorSaveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível guardar a foto no aparelho. Confira se há espaço livre.'**
  String get photoErrorSaveFailed;

  /// No description provided for @photoNoticeTitle.
  ///
  /// In pt, this message translates to:
  /// **'As fotos ficam neste aparelho'**
  String get photoNoticeTitle;

  /// No description provided for @photoNoticeBody.
  ///
  /// In pt, this message translates to:
  /// **'As fotos dos cards são guardadas só aqui, e a ACP Projects não as recebe. Se o aparelho for perdido ou quebrar, elas se perdem junto. Para não perdê-las, exporte as pranchas e guarde o arquivo fora do aparelho.\n\nUse apenas fotos que você tem direito de usar. Se aparecerem pessoas reconhecíveis, tenha a permissão delas, ou do responsável, antes de usar ou compartilhar a foto.'**
  String get photoNoticeBody;

  /// No description provided for @photoNoticeOk.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get photoNoticeOk;

  /// No description provided for @photoSizeNoticeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Muitas fotos guardadas'**
  String get photoSizeNoticeTitle;

  /// No description provided for @photoSizeNoticeBody.
  ///
  /// In pt, this message translates to:
  /// **'As fotos já ocupam {megabytes} MB. Perto de 25 MB, a cópia de segurança automática do Android deixa de ser feita. Exporte as pranchas e guarde o arquivo fora do aparelho.'**
  String photoSizeNoticeBody(int megabytes);

  /// No description provided for @boardFilePhotosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Incluir as fotos?'**
  String get boardFilePhotosTitle;

  /// No description provided for @boardFilePhotosBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{O arquivo terá 1 foto própria, contando as das pranchas ligadas.} other{O arquivo terá {count} fotos próprias, contando as das pranchas ligadas.}} Ele não tem senha: quem o receber poderá ver as fotos. Sem as fotos, os cards ficam só com o texto e o pictograma.'**
  String boardFilePhotosBody(int count);

  /// No description provided for @boardFilePhotosInclude.
  ///
  /// In pt, this message translates to:
  /// **'Incluir fotos'**
  String get boardFilePhotosInclude;

  /// No description provided for @boardFilePhotosExclude.
  ///
  /// In pt, this message translates to:
  /// **'Sem fotos'**
  String get boardFilePhotosExclude;

  /// No description provided for @boardFilePhotosTooLargeBody.
  ///
  /// In pt, this message translates to:
  /// **'Com as fotos, o arquivo passa do limite de 40 MB. Você pode exportar sem as fotos.'**
  String get boardFilePhotosTooLargeBody;

  /// No description provided for @boardFilePhotosLicense.
  ///
  /// In pt, this message translates to:
  /// **'As fotos deste arquivo foram feitas ou escolhidas por quem criou as pranchas. Não são pictogramas do ARASAAC e não estão sob a licença do ARASAAC.'**
  String get boardFilePhotosLicense;

  /// No description provided for @pdfPhotosNotice.
  ///
  /// In pt, this message translates to:
  /// **'As fotografias incorporadas pelo usuário são conteúdos independentes e não fazem parte dos recursos do ARASAAC.'**
  String get pdfPhotosNotice;

  /// No description provided for @pdfMissingImagesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Faltam imagens'**
  String get pdfMissingImagesTitle;

  /// No description provided for @pdfMissingImagesMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 card sairá sem a imagem: a foto não está no aparelho ou o pictograma não pôde ser baixado.} other{{count} cards sairão sem a imagem: há fotos que não estão no aparelho ou pictogramas que não puderam ser baixados.}}'**
  String pdfMissingImagesMessage(int count);

  /// No description provided for @boardsTitleWithProfile.
  ///
  /// In pt, this message translates to:
  /// **'Pranchas · {name}'**
  String boardsTitleWithProfile(String name);

  /// No description provided for @profileDefaultName.
  ///
  /// In pt, this message translates to:
  /// **'Perfil 1'**
  String get profileDefaultName;

  /// No description provided for @profilesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfis'**
  String get profilesTitle;

  /// No description provided for @profilesButtonHint.
  ///
  /// In pt, this message translates to:
  /// **'Trocar, criar, renomear ou excluir perfis'**
  String get profilesButtonHint;

  /// No description provided for @profileInUse.
  ///
  /// In pt, this message translates to:
  /// **'Em uso'**
  String get profileInUse;

  /// No description provided for @profileInUseAnnounce.
  ///
  /// In pt, this message translates to:
  /// **'Em uso: {name}.'**
  String profileInUseAnnounce(String name);

  /// No description provided for @profileNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo perfil'**
  String get profileNew;

  /// No description provided for @profileRename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear perfil'**
  String get profileRename;

  /// No description provided for @profileDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir perfil'**
  String get profileDelete;

  /// No description provided for @profileNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome ou código do perfil'**
  String get profileNameLabel;

  /// No description provided for @profileNameHelp.
  ///
  /// In pt, this message translates to:
  /// **'Use só um nome ou código, como “Casa” ou “A1”. Não use dados pessoais, como o nome completo de uma pessoa.'**
  String get profileNameHelp;

  /// No description provided for @profileNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome ao perfil.'**
  String get profileNameRequired;

  /// No description provided for @profileDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir perfil?'**
  String get profileDeleteTitle;

  /// No description provided for @profileDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'O perfil “{name}” será excluído. {count, plural, =0{Ele não tem pranchas.} =1{A prancha dele e os cards dela também serão excluídos.} other{As {count} pranchas dele e os cards delas também serão excluídos.}} Isso não pode ser desfeito.'**
  String profileDeleteMessage(String name, int count);

  /// No description provided for @profileDeleteLast.
  ///
  /// In pt, this message translates to:
  /// **'O último perfil não pode ser excluído.'**
  String get profileDeleteLast;

  /// No description provided for @boardFilesExportAllProfile.
  ///
  /// In pt, this message translates to:
  /// **'Exportar todas as pranchas de “{name}”'**
  String boardFilesExportAllProfile(String name);

  /// No description provided for @commonClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get commonClose;

  /// No description provided for @tutorialSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get tutorialSkip;

  /// No description provided for @tutorialNext.
  ///
  /// In pt, this message translates to:
  /// **'Próximo'**
  String get tutorialNext;

  /// No description provided for @tutorialPrevious.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get tutorialPrevious;

  /// No description provided for @tutorialStepOf.
  ///
  /// In pt, this message translates to:
  /// **'Passo {current} de {total}'**
  String tutorialStepOf(int current, int total);

  /// No description provided for @tutorialHelpTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda: como usar o Privox'**
  String get tutorialHelpTooltip;

  /// No description provided for @tutorialSettingsButton.
  ///
  /// In pt, this message translates to:
  /// **'Ver o tutorial'**
  String get tutorialSettingsButton;

  /// No description provided for @tutorialStep1Title.
  ///
  /// In pt, this message translates to:
  /// **'Toque para falar'**
  String get tutorialStep1Title;

  /// No description provided for @tutorialStep2Title.
  ///
  /// In pt, this message translates to:
  /// **'Monte sua frase'**
  String get tutorialStep2Title;

  /// No description provided for @tutorialStep3Title.
  ///
  /// In pt, this message translates to:
  /// **'Proteja o modo de edição'**
  String get tutorialStep3Title;

  /// No description provided for @tutorialStep4Title.
  ///
  /// In pt, this message translates to:
  /// **'Crie e organize'**
  String get tutorialStep4Title;

  /// No description provided for @tutorialStep5Title.
  ///
  /// In pt, this message translates to:
  /// **'Imprima e guarde'**
  String get tutorialStep5Title;

  /// No description provided for @tutorialStep6Title.
  ///
  /// In pt, this message translates to:
  /// **'Ajuste o Privox para você'**
  String get tutorialStep6Title;

  /// No description provided for @updateAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Há uma versão nova do Privox.'**
  String get updateAvailable;

  /// No description provided for @updateNow.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get updateNow;

  /// No description provided for @updateNotNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get updateNotNow;

  /// No description provided for @updateDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando a atualização. Você pode continuar usando o app.'**
  String get updateDownloading;

  /// No description provided for @updateReady.
  ///
  /// In pt, this message translates to:
  /// **'Atualização baixada. Reinicie o Privox para concluir.'**
  String get updateReady;

  /// No description provided for @updateRestart.
  ///
  /// In pt, this message translates to:
  /// **'Reiniciar'**
  String get updateRestart;

  /// No description provided for @updateLater.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get updateLater;

  /// No description provided for @updateFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar agora. Você também pode atualizar pela Play Store.'**
  String get updateFailed;

  /// No description provided for @backupMenu.
  ///
  /// In pt, this message translates to:
  /// **'Backup de todos os perfis'**
  String get backupMenu;

  /// No description provided for @backupBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{O arquivo terá o nome do perfil e as pranchas dele.} other{O arquivo terá os nomes dos {count} perfis e as pranchas de cada um.}} Ele não tem senha: guarde em local seguro. Para restaurar, use “Importar pranchas”.'**
  String backupBody(int count);

  /// No description provided for @backupPhotos.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Há 1 foto própria. Sem ela, o card volta só com o texto e o pictograma.} other{Há {count} fotos próprias. Sem elas, os cards voltam só com o texto e o pictograma.}}'**
  String backupPhotos(int count);

  /// No description provided for @backupSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar backup'**
  String get backupSave;

  /// No description provided for @backupTooLargeBody.
  ///
  /// In pt, this message translates to:
  /// **'Com as fotos, o backup passa do limite de tamanho. Sem elas, os cards voltam só com o texto e o pictograma.'**
  String get backupTooLargeBody;

  /// No description provided for @backupSaved.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Backup salvo com 1 perfil.} other{Backup salvo com {count} perfis.}}'**
  String backupSaved(int count);

  /// No description provided for @backupRestoreTitle.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar backup?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Este arquivo tem 1 perfil.} other{Este arquivo tem {count} perfis.}} Os perfis e as pranchas serão acrescentados. Nada do que já está neste aparelho é apagado.'**
  String backupRestoreBody(int count);

  /// No description provided for @backupRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar'**
  String get backupRestore;

  /// No description provided for @backupRestoring.
  ///
  /// In pt, this message translates to:
  /// **'Restaurando o backup…'**
  String get backupRestoring;

  /// No description provided for @backupRestored.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 perfil restaurado.} other{{count} perfis restaurados.}}'**
  String backupRestored(int count);

  /// No description provided for @updateIndicator.
  ///
  /// In pt, this message translates to:
  /// **'Há uma versão nova do Privox. Atualize no modo de edição.'**
  String get updateIndicator;

  /// No description provided for @tutorialStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar a usar'**
  String get tutorialStart;

  /// No description provided for @tutorialStep1Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Um toque é suficiente para se comunicar.'**
  String get tutorialStep1Subtitle;

  /// No description provided for @tutorialStep1Item1Title.
  ///
  /// In pt, this message translates to:
  /// **'Toque em um card'**
  String get tutorialStep1Item1Title;

  /// No description provided for @tutorialStep1Item1Body.
  ///
  /// In pt, this message translates to:
  /// **'O Privox fala a palavra e adiciona o card à barra de frase, no alto da tela.'**
  String get tutorialStep1Item1Body;

  /// No description provided for @tutorialStep1Item2Title.
  ///
  /// In pt, this message translates to:
  /// **'Explore outras pranchas'**
  String get tutorialStep1Item2Title;

  /// No description provided for @tutorialStep1Item2Body.
  ///
  /// In pt, this message translates to:
  /// **'Alguns cards abrem outra prancha depois que a palavra é falada.'**
  String get tutorialStep1Item2Body;

  /// No description provided for @tutorialStep2Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Os cards tocados aparecem na barra de frase.'**
  String get tutorialStep2Subtitle;

  /// No description provided for @tutorialStep2Item1Title.
  ///
  /// In pt, this message translates to:
  /// **'Ouça a frase inteira'**
  String get tutorialStep2Item1Title;

  /// No description provided for @tutorialStep2Item1Body.
  ///
  /// In pt, this message translates to:
  /// **'Toque no botão de falar para ouvir todos os cards da barra.'**
  String get tutorialStep2Item1Body;

  /// No description provided for @tutorialStep2Item2Title.
  ///
  /// In pt, this message translates to:
  /// **'Apague com controle'**
  String get tutorialStep2Item2Title;

  /// No description provided for @tutorialStep2Item2Body.
  ///
  /// In pt, this message translates to:
  /// **'Apague só a última palavra ou limpe toda a frase.'**
  String get tutorialStep2Item2Body;

  /// No description provided for @tutorialStep2Item3Title.
  ///
  /// In pt, this message translates to:
  /// **'Mude a ordem'**
  String get tutorialStep2Item3Title;

  /// No description provided for @tutorialStep2Item3Body.
  ///
  /// In pt, this message translates to:
  /// **'Arraste os cards na barra para reorganizar a frase.'**
  String get tutorialStep2Item3Body;

  /// No description provided for @tutorialStep3Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Só quem desbloqueia pode criar ou editar.'**
  String get tutorialStep3Subtitle;

  /// No description provided for @tutorialStep3Item1Title.
  ///
  /// In pt, this message translates to:
  /// **'Sem PIN'**
  String get tutorialStep3Item1Title;

  /// No description provided for @tutorialStep3Item1Body.
  ///
  /// In pt, this message translates to:
  /// **'Segure o cadeado por 1,5 segundo para entrar no modo de edição.'**
  String get tutorialStep3Item1Body;

  /// No description provided for @tutorialStep3Item2Title.
  ///
  /// In pt, this message translates to:
  /// **'Com PIN'**
  String get tutorialStep3Item2Title;

  /// No description provided for @tutorialStep3Item2Body.
  ///
  /// In pt, this message translates to:
  /// **'Toque no cadeado e digite o código definido nos Ajustes.'**
  String get tutorialStep3Item2Body;

  /// No description provided for @tutorialStep3Item3Title.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio automático'**
  String get tutorialStep3Item3Title;

  /// No description provided for @tutorialStep3Item3Body.
  ///
  /// In pt, this message translates to:
  /// **'A edição trava após um tempo sem toques ou quando o app vai para segundo plano.'**
  String get tutorialStep3Item3Body;

  /// No description provided for @tutorialStep4Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'No modo de edição, deixe seus cards e pranchas do seu jeito.'**
  String get tutorialStep4Subtitle;

  /// No description provided for @tutorialStep4Item1Title.
  ///
  /// In pt, this message translates to:
  /// **'Crie um card'**
  String get tutorialStep4Item1Title;

  /// No description provided for @tutorialStep4Item1Body.
  ///
  /// In pt, this message translates to:
  /// **'Toque em + e use texto, pictograma do ARASAAC ou foto. Escolha também a cor e o tamanho.'**
  String get tutorialStep4Item1Body;

  /// No description provided for @tutorialStep4Item2Title.
  ///
  /// In pt, this message translates to:
  /// **'Edite e mova'**
  String get tutorialStep4Item2Title;

  /// No description provided for @tutorialStep4Item2Body.
  ///
  /// In pt, this message translates to:
  /// **'Toque no card para editar. Segure e arraste para mover; solte sobre outro card para trocar os dois de lugar.'**
  String get tutorialStep4Item2Body;

  /// No description provided for @tutorialStep4Item3Title.
  ///
  /// In pt, this message translates to:
  /// **'Com leitor de tela'**
  String get tutorialStep4Item3Title;

  /// No description provided for @tutorialStep4Item3Body.
  ///
  /// In pt, this message translates to:
  /// **'Use o botão “Mover…” no editor para mudar o card de posição.'**
  String get tutorialStep4Item3Body;

  /// No description provided for @tutorialStep5Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhe suas pranchas e mantenha uma cópia de segurança.'**
  String get tutorialStep5Subtitle;

  /// No description provided for @tutorialStep5Item1Title.
  ///
  /// In pt, this message translates to:
  /// **'No menu de cada prancha'**
  String get tutorialStep5Item1Title;

  /// No description provided for @tutorialStep5Item1Body.
  ///
  /// In pt, this message translates to:
  /// **'Imprima, compartilhe em PDF ou exporte o arquivo da prancha.'**
  String get tutorialStep5Item1Body;

  /// No description provided for @tutorialStep5Item2Title.
  ///
  /// In pt, this message translates to:
  /// **'Na lista de pranchas'**
  String get tutorialStep5Item2Title;

  /// No description provided for @tutorialStep5Item2Body.
  ///
  /// In pt, this message translates to:
  /// **'Exporte todas as pranchas do perfil ou importe um arquivo. A importação só acrescenta conteúdo.'**
  String get tutorialStep5Item2Body;

  /// No description provided for @tutorialStep5Item3Title.
  ///
  /// In pt, this message translates to:
  /// **'Faça uma cópia de segurança'**
  String get tutorialStep5Item3Title;

  /// No description provided for @tutorialStep5Item3Body.
  ///
  /// In pt, this message translates to:
  /// **'Salve o “Backup de todos os perfis” e guarde o arquivo fora do aparelho.'**
  String get tutorialStep5Item3Body;

  /// No description provided for @tutorialStep6Subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfis, preferências e ajuda em um só lugar.'**
  String get tutorialStep6Subtitle;

  /// No description provided for @tutorialStep6Item1Title.
  ///
  /// In pt, this message translates to:
  /// **'Um perfil para cada pessoa'**
  String get tutorialStep6Item1Title;

  /// No description provided for @tutorialStep6Item1Body.
  ///
  /// In pt, this message translates to:
  /// **'No modo de edição, toque no título da lista para trocar ou criar perfis. Use apenas um nome ou código, sem dados pessoais.'**
  String get tutorialStep6Item1Body;

  /// No description provided for @tutorialStep6Item2Title.
  ///
  /// In pt, this message translates to:
  /// **'Suas preferências'**
  String get tutorialStep6Item2Title;

  /// No description provided for @tutorialStep6Item2Body.
  ///
  /// In pt, this message translates to:
  /// **'Nos Ajustes, configure tema, PIN, bloqueio automático e idioma.'**
  String get tutorialStep6Item2Body;

  /// No description provided for @tutorialStep6Item3Title.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda sempre disponível'**
  String get tutorialStep6Item3Title;

  /// No description provided for @tutorialStep6Item3Body.
  ///
  /// In pt, this message translates to:
  /// **'Toque em ? para abrir este tutorial quando quiser.'**
  String get tutorialStep6Item3Body;

  /// No description provided for @tutorialStep6Item4Title.
  ///
  /// In pt, this message translates to:
  /// **'Atualizações'**
  String get tutorialStep6Item4Title;

  /// No description provided for @tutorialStep6Item4Body.
  ///
  /// In pt, this message translates to:
  /// **'Um ícone no alto da tela avisa que há versão nova. A atualização é feita no modo de edição.'**
  String get tutorialStep6Item4Body;

  /// No description provided for @tutorialWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Olá!\nQue bom ter você aqui.'**
  String get tutorialWelcomeTitle;

  /// No description provided for @tutorialWelcomeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O Privox ajuda você a se comunicar com imagens, palavras e voz.'**
  String get tutorialWelcomeSubtitle;

  /// No description provided for @tutorialWelcomeCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vamos começar, no seu ritmo?'**
  String get tutorialWelcomeCardTitle;

  /// No description provided for @tutorialWelcomeCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Este tutorial mostra os primeiros passos. Você pode voltar e rever cada explicação.'**
  String get tutorialWelcomeCardBody;

  /// No description provided for @tutorialWelcomeButton.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer o Privox'**
  String get tutorialWelcomeButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
