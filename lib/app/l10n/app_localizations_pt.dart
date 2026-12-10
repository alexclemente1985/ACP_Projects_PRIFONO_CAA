// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Privox';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get themeSectionTitle => 'Aparência';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get languageSectionTitle => 'Idioma';

  @override
  String get languageAutomatic => 'Automático';

  @override
  String get languageHelp =>
      'O idioma vale para o app, para a busca de pictogramas e para a voz.';

  @override
  String get creditsButton => 'Sobre e créditos';

  @override
  String get boardsTitle => 'Pranchas';

  @override
  String get boardsEmptyTitle => 'Nenhuma prancha ainda';

  @override
  String get boardsEmptyMessage =>
      'Crie a sua primeira prancha de comunicação.';

  @override
  String get boardsEmptyAction => 'Criar primeira prancha';

  @override
  String get boardsLoadError => 'Não foi possível carregar as pranchas.';

  @override
  String get boardNew => 'Nova prancha';

  @override
  String get boardEdit => 'Editar';

  @override
  String get boardDelete => 'Excluir';

  @override
  String get boardMoreOptions => 'Mais opções';

  @override
  String boardGridSummary(int columns, int rows) {
    String _temp0 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns colunas',
      one: '1 coluna',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows linhas',
      one: '1 linha',
    );
    return '$_temp0 × $_temp1';
  }

  @override
  String get boardActionFailed =>
      'Não foi possível concluir a ação. Tente novamente.';

  @override
  String boardGridTooSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return 'Remova $_temp0 antes de reduzir a grade.';
  }

  @override
  String get boardEmptyHint => 'Toque no + para adicionar o primeiro card.';

  @override
  String boardFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'todas as $count posições estão ocupadas',
      one: 'a única posição está ocupada',
    );
    return 'Prancha cheia: $_temp0. Aumente a grade ou libere posições para adicionar mais.';
  }

  @override
  String get boardCardsLoadError => 'Não foi possível carregar os cards.';

  @override
  String get cardAdd => 'Adicionar card';

  @override
  String cardAddAt(int row, int column) {
    return 'Adicionar card na linha $row, coluna $column';
  }

  @override
  String get cardEditorNewTitle => 'Novo card';

  @override
  String get cardEditorEditTitle => 'Editar card';

  @override
  String get cardLabelLabel => 'Texto do card';

  @override
  String get cardLabelRequired => 'Escreva o texto do card.';

  @override
  String get cardSpeechLabel => 'Texto falado (opcional)';

  @override
  String get cardSpeechHelper => 'Se ficar vazio, o app fala o texto do card.';

  @override
  String get cardSaving => 'Salvando…';

  @override
  String get cardSymbolSectionTitle => 'Pictograma';

  @override
  String get cardSymbolChoose => 'Escolher pictograma';

  @override
  String get cardSymbolChange => 'Trocar pictograma';

  @override
  String get cardSymbolRemove => 'Remover pictograma';

  @override
  String get cardSymbolDownloading => 'Baixando o pictograma…';

  @override
  String get cardSymbolFailedHint =>
      'Tente de novo ou remova o pictograma para salvar só com texto.';

  @override
  String get cardClassSectionTitle => 'Classe gramatical';

  @override
  String get cardClassHelper =>
      'A cor do card segue a Chave de Fitzgerald. Escolha a classe da palavra.';

  @override
  String get wordClassNone => 'Nenhuma';

  @override
  String get wordClassPronoun => 'Pronome';

  @override
  String get wordClassVerb => 'Verbo';

  @override
  String get wordClassNoun => 'Substantivo';

  @override
  String get wordClassAdjective => 'Adjetivo';

  @override
  String get wordClassPreposition => 'Preposição ou palavra social';

  @override
  String get wordClassQuestion => 'Pergunta';

  @override
  String get wordClassNegation => 'Negação ou urgência';

  @override
  String get wordClassAdverb => 'Advérbio';

  @override
  String get wordClassConjunction => 'Conjunção';

  @override
  String get wordClassDeterminer => 'Determinante';

  @override
  String get cardDelete => 'Excluir card';

  @override
  String get cardDeleteTitle => 'Excluir card?';

  @override
  String cardDeleteMessage(String label) {
    return 'O card “$label” será excluído. Isso não pode ser desfeito.';
  }

  @override
  String get boardFormNewTitle => 'Nova prancha';

  @override
  String get boardFormEditTitle => 'Editar prancha';

  @override
  String get boardFormNameLabel => 'Nome da prancha';

  @override
  String get boardFormNameRequired => 'Dê um nome à prancha.';

  @override
  String get boardFormColumns => 'Colunas';

  @override
  String get boardFormRows => 'Linhas';

  @override
  String get boardColumnsDecrease => 'Diminuir colunas';

  @override
  String get boardColumnsIncrease => 'Aumentar colunas';

  @override
  String get boardRowsDecrease => 'Diminuir linhas';

  @override
  String get boardRowsIncrease => 'Aumentar linhas';

  @override
  String boardFormShrinkBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return 'Há $_temp0 na última coluna ou linha. Para reduzir mais a grade, esvazie esse espaço antes.';
  }

  @override
  String get boardDeleteTitle => 'Excluir prancha?';

  @override
  String boardDeleteMessage(String name) {
    return 'A prancha “$name” e todos os seus cards serão excluídos. Isso não pode ser desfeito.';
  }

  @override
  String get searchTitle => 'Buscar pictogramas';

  @override
  String get searchHint => 'Digite uma palavra';

  @override
  String get searchClear => 'Limpar busca';

  @override
  String get searchLoading => 'Buscando';

  @override
  String get searchIdleMessage => 'Digite uma palavra para buscar pictogramas.';

  @override
  String searchEmptyMessage(String query) {
    return 'Nenhum pictograma encontrado para “$query”.';
  }

  @override
  String get searchErrorOffline =>
      'Sem conexão com a internet. Verifique a rede e tente de novo.';

  @override
  String get searchErrorTimeout => 'A busca demorou demais. Tente novamente.';

  @override
  String get searchErrorServer =>
      'O serviço de pictogramas está indisponível no momento.';

  @override
  String get searchErrorGeneric =>
      'Não foi possível ler a resposta do serviço de pictogramas.';

  @override
  String get searchRetry => 'Tentar de novo';

  @override
  String get imageUnavailable => 'Imagem indisponível';

  @override
  String get speechVoiceMissing =>
      'Não há voz em português do Brasil neste aparelho. Instale uma nos ajustes de voz do aparelho.';

  @override
  String get speechFailed => 'Não foi possível falar agora. Tente de novo.';

  @override
  String get attributionShort =>
      'Pictogramas: ARASAAC (Governo de Aragão), licença CC BY-NC-SA. Toque para ver os créditos.';

  @override
  String get creditsTitle => 'Sobre e créditos';

  @override
  String get creditsArasaacTitle => 'Pictogramas';

  @override
  String get creditsArasaacOfficial =>
      'Los símbolos pictográficos utilizados son propiedad del Gobierno de Aragón y han sido creados por Sergio Palao para ARASAAC (http://www.arasaac.org), que los distribuye bajo Licencia Creative Commons BY-NC-SA.';

  @override
  String get creditsArasaacBody =>
      'Os símbolos pictográficos utilizados são de propriedade do Governo de Aragão e foram criados por Sergio Palao para o ARASAAC (https://arasaac.org), que os distribui sob licença Creative Commons (BY-NC-SA).';

  @override
  String get creditsArasaacTerms =>
      'Os pictogramas são para uso não comercial. Ao compartilhar pictogramas ou pranchas feitas com eles, mantenha a atribuição ao ARASAAC e use a mesma licença (CC BY-NC-SA).';

  @override
  String get creditsPrivacyTitle => 'Privacidade da busca';

  @override
  String get creditsPrivacyBody =>
      'Ao buscar pictogramas, a palavra digitada e o endereço IP do aparelho são enviados aos servidores do ARASAAC. O app não envia dados pessoais nem usa conta. Os pictogramas que você escolhe ficam salvos no aparelho para funcionar sem internet.';

  @override
  String get aboutTagline =>
      'Pranchas de comunicação gratuitas, sem conta e sem anúncios.';

  @override
  String get aboutMakersTitle => 'Quem faz o Privox';

  @override
  String get aboutMadeBy => 'Desenvolvido por ACP Projects.';

  @override
  String get aboutClinic =>
      'Em parceria com o consultório PRIFONO, da fonoaudióloga Priscilla de Sá.';

  @override
  String get aboutPolicyTitle => 'Política de privacidade';

  @override
  String get aboutPolicyBody =>
      'A política de privacidade completa fica neste endereço:';

  @override
  String get sentenceBarLabel => 'Frase';

  @override
  String get sentenceHint => 'Toque nos cards para montar uma frase.';

  @override
  String get sentenceSpeak => 'Falar a frase';

  @override
  String get sentenceDeleteLast => 'Apagar a última palavra';

  @override
  String get sentenceClear => 'Limpar a frase';

  @override
  String get editLockEnter =>
      'Entrar no modo de edição. Segure para destravar.';

  @override
  String get editLockLeave => 'Sair do modo de edição';

  @override
  String get editLockHoldHint =>
      'Segure o cadeado por 1,5 segundo para editar.';

  @override
  String get editModeHint => 'Modo de edição: toque num card para editar.';

  @override
  String get boardEmptyUseHint =>
      'Esta prancha está vazia. Segure o cadeado por 1,5 segundo para adicionar cards.';

  @override
  String get cardLinkTitle => 'Abrir outra prancha ao tocar';

  @override
  String get cardLinkNone => 'Nenhuma (o card só fala)';

  @override
  String get cardLinkEmpty =>
      'Crie outra prancha para poder ligar este card a ela.';

  @override
  String get cardOpensBoardHint => 'Abre outra prancha';

  @override
  String get sentenceChipHint =>
      'Toque para remover ou mover. Segure e arraste para reorganizar.';

  @override
  String get sentenceChipUntitled => 'Palavra sem texto';

  @override
  String get sentenceRemoveWord => 'Remover da frase';

  @override
  String get sentenceMoveLeft => 'Mover para a esquerda';

  @override
  String get sentenceMoveRight => 'Mover para a direita';

  @override
  String get pinSectionTitle => 'Proteção da edição';

  @override
  String get pinSectionHelp =>
      'Com PIN, entrar no modo de edição exige digitar 4 números. Isso impede que crianças alterem as pranchas.';

  @override
  String get pinSwitchTitle => 'Pedir PIN para editar';

  @override
  String get pinOn => 'Ligado';

  @override
  String get pinOff => 'Desligado';

  @override
  String get pinChange => 'Trocar PIN';

  @override
  String get pinEnterTitle => 'Digite o PIN';

  @override
  String get pinWrong => 'PIN incorreto. Tente de novo.';

  @override
  String get pinForgot => 'Esqueci o PIN';

  @override
  String get pinSetupTitle => 'Escolha um PIN de 4 números';

  @override
  String get pinSetupHelp =>
      'Anote o PIN em lugar seguro. Se esquecer, uma conta de multiplicar libera a edição.';

  @override
  String get pinConfirmTitle => 'Digite o PIN de novo';

  @override
  String get pinMismatch => 'Os PINs não são iguais. Escolha de novo.';

  @override
  String get pinSaved => 'PIN ligado.';

  @override
  String get pinChanged => 'PIN trocado.';

  @override
  String get pinRemoved => 'PIN desligado.';

  @override
  String get pinSaveFailed => 'Não foi possível salvar o PIN. Tente de novo.';

  @override
  String get pinBackspace => 'Apagar o último número';

  @override
  String pinDotsLabel(int filled, int total) {
    return '$filled de $total números digitados';
  }

  @override
  String get pinForgotTitle => 'Esqueci o PIN';

  @override
  String pinForgotQuestion(int a, int b) {
    return 'Para liberar a edição, resolva: quanto é $a × $b?';
  }

  @override
  String get pinForgotAnswer => 'Resposta';

  @override
  String get pinForgotWrong => 'Resposta errada. Esta é outra conta.';

  @override
  String get pinForgotConfirm => 'Liberar';

  @override
  String get commonLoading => 'Carregando';

  @override
  String get editLockTapHint => 'ver como destravar';

  @override
  String get editLockLongPressHint => 'destravar a edição';

  @override
  String get editModeOnAnnounce => 'Modo de edição ativado.';

  @override
  String get editModeOffAnnounce => 'Modo de edição desativado.';

  @override
  String boardMoreOptionsFor(String name) {
    return 'Mais opções de $name';
  }

  @override
  String get splashSkipHint => 'Toque para pular a abertura.';

  @override
  String boardFormCellTooSmall(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max colunas',
      one: '1 coluna',
    );
    return 'Neste aparelho, com mais de $_temp0 os cards ficam pequenos demais para tocar com facilidade. Considere usar menos colunas.';
  }

  @override
  String get editIdleSectionTitle => 'Bloqueio automático da edição';

  @override
  String get editIdleHelp =>
      'Depois de ficar esse tempo sem tocar na tela, o modo de edição trava sozinho e o app volta ao modo de uso.';

  @override
  String get editIdleOff => 'Nunca';

  @override
  String editIdleMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get editIdleLockedNotice => 'Edição bloqueada por inatividade.';

  @override
  String get cardMove => 'Mover…';

  @override
  String get cardMoveTitle => 'Mover card';

  @override
  String cardMoveRowOf(int row, int total) {
    return 'Linha $row de $total';
  }

  @override
  String cardMoveColumnOf(int column, int total) {
    return 'Coluna $column de $total';
  }

  @override
  String get cardMoveRowPrev => 'Linha anterior (para cima)';

  @override
  String get cardMoveRowNext => 'Próxima linha (para baixo)';

  @override
  String get cardMoveColumnPrev => 'Coluna anterior (para a esquerda)';

  @override
  String get cardMoveColumnNext => 'Próxima coluna (para a direita)';

  @override
  String cardMoveWillMove(int row, int column) {
    return 'Vai para a linha $row, coluna $column.';
  }

  @override
  String cardMoveWillSwap(String label) {
    return 'Troca de lugar com “$label”.';
  }

  @override
  String get cardMoveBlocked => 'Não cabe aí.';

  @override
  String get cardMoveUnchanged => 'Já está nesta posição.';

  @override
  String get cardMoveConfirm => 'Mover';

  @override
  String get cardMoveDone => 'Card movido.';

  @override
  String get cardSwapDone => 'Cards trocados de lugar.';

  @override
  String get cardSizeTitle => 'Tamanho do card';

  @override
  String get cardSizeHelp =>
      'O card cresce para a direita e para baixo, só sobre posições em branco. O tamanho vale quando você salva.';

  @override
  String cardSizeSummary(int width, int height) {
    return 'Tamanho: $width × $height posições (largura × altura).';
  }

  @override
  String get cardSizeNoRoomRight => 'Não há espaço para crescer à direita.';

  @override
  String get cardSizeNoRoomBelow => 'Não há espaço para crescer para baixo.';

  @override
  String cardSizeWidthOf(int current, int total) {
    return 'Largura: $current de $total';
  }

  @override
  String cardSizeHeightOf(int current, int total) {
    return 'Altura: $current de $total';
  }

  @override
  String get cardSizeWidthDecrease => 'Diminuir a largura';

  @override
  String get cardSizeWidthIncrease => 'Aumentar a largura';

  @override
  String get cardSizeHeightDecrease => 'Diminuir a altura';

  @override
  String get cardSizeHeightIncrease => 'Aumentar a altura';

  @override
  String get cardSizeNotFit =>
      'O tamanho escolhido não cabe mais. Ajuste e salve de novo.';

  @override
  String get boardPrint => 'Imprimir';

  @override
  String get boardSharePdf => 'Compartilhar PDF';

  @override
  String get pdfPreparing => 'Preparando o PDF…';

  @override
  String get pdfEmptyBoard =>
      'Esta prancha ainda não tem cards. Adicione um card antes de gerar o PDF.';

  @override
  String get pdfFailed => 'Não foi possível gerar o PDF. Tente novamente.';

  @override
  String get pdfMissingTitle => 'Faltam pictogramas';

  @override
  String pdfMissingMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Não foi possível baixar $count pictogramas. Verifique a internet. Se continuar, esses cards sairão sem as figuras.',
      one: 'Não foi possível baixar 1 pictograma. Verifique a internet. Se continuar, esse card sairá sem a figura.',
    );
    return '$_temp0';
  }

  @override
  String get pdfMissingContinue => 'Continuar mesmo assim';

  @override
  String get creditsLicenses => 'Licenças';

  @override
  String get boardExportFile => 'Exportar arquivo';

  @override
  String get boardFilesSectionTitle => 'Arquivo de pranchas';

  @override
  String get boardFilesHelp =>
      'Guarde uma cópia das pranchas no aparelho ou em um serviço de nuvem seu, ou traga pranchas de um arquivo. Importar só acrescenta: nada é substituído.';

  @override
  String get boardFilesExportAll => 'Exportar todas as pranchas';

  @override
  String get boardFilesImport => 'Importar pranchas';

  @override
  String boardFileSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arquivo salvo com $count pranchas.',
      one: 'Arquivo salvo com 1 prancha.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileNothingToExport => 'Ainda não há pranchas para exportar.';

  @override
  String get boardFileExportFailed =>
      'Não foi possível salvar o arquivo. Tente novamente.';

  @override
  String get boardFileImporting => 'Importando as pranchas…';

  @override
  String boardFileImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pranchas importadas.',
      one: '1 prancha importada.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileInvalid =>
      'Este arquivo não é um arquivo de pranchas do Privox ou está danificado.';

  @override
  String get boardFileNewer =>
      'Este arquivo foi criado por uma versão mais nova do Privox. Atualize o app.';

  @override
  String get boardFileTooLarge => 'O arquivo é grande demais.';

  @override
  String get boardFileImportFailed =>
      'Não foi possível importar. Nada foi alterado.';

  @override
  String boardFileMissingMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Não foi possível baixar $count pictogramas. Verifique a internet. Se importar assim mesmo, os cards ficam sem as figuras; gerar o PDF da prancha com internet baixa o que faltar.',
      one: 'Não foi possível baixar 1 pictograma. Verifique a internet. Se importar assim mesmo, o card fica sem a figura; gerar o PDF da prancha com internet baixa o que faltar.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileMissingContinue => 'Importar assim mesmo';

  @override
  String get sentenceSpeakShort => 'Falar';

  @override
  String get settingsSentenceBarSection => 'Barra de frase';

  @override
  String get settingsSentenceBarFullWidth => 'Usar a largura toda da tela';

  @override
  String get settingsSentenceBarFullWidthHelp =>
      'No celular em pé, a frase ocupa uma linha inteira, com figuras maiores, e os botões ficam embaixo.';

  @override
  String get cardImageSectionTitle => 'Imagem';

  @override
  String get cardPhotoChoose => 'Foto';

  @override
  String get cardPhotoChange => 'Trocar foto';

  @override
  String get cardPhotoRemove => 'Remover foto';

  @override
  String get cardPhotoSourceTitle => 'Foto do card';

  @override
  String get cardPhotoTake => 'Tirar foto';

  @override
  String get cardPhotoGallery => 'Escolher da galeria';

  @override
  String get cardPhotoProcessing => 'Preparando a foto…';

  @override
  String get cardPhotoReady => 'Foto adicionada ao card.';

  @override
  String get photoErrorTooLarge =>
      'Esta imagem é grande demais. Escolha outra.';

  @override
  String get photoErrorUnreadable =>
      'Não foi possível ler esta imagem. Escolha outra.';

  @override
  String get photoErrorPickerFailed =>
      'Não foi possível abrir a câmera ou a galeria. Tente de novo.';

  @override
  String get photoErrorSaveFailed =>
      'Não foi possível guardar a foto no aparelho. Confira se há espaço livre.';

  @override
  String get photoNoticeTitle => 'As fotos ficam neste aparelho';

  @override
  String get photoNoticeBody =>
      'As fotos dos cards são guardadas só aqui, e a ACP Projects não as recebe. Se o aparelho for perdido ou quebrar, elas se perdem junto. Para não perdê-las, exporte as pranchas e guarde o arquivo fora do aparelho.\n\nUse apenas fotos que você tem direito de usar. Se aparecerem pessoas reconhecíveis, tenha a permissão delas, ou do responsável, antes de usar ou compartilhar a foto.';

  @override
  String get photoNoticeOk => 'Entendi';

  @override
  String get photoSizeNoticeTitle => 'Muitas fotos guardadas';

  @override
  String photoSizeNoticeBody(int megabytes) {
    return 'As fotos já ocupam $megabytes MB. Perto de 25 MB, a cópia de segurança automática do Android deixa de ser feita. Exporte as pranchas e guarde o arquivo fora do aparelho.';
  }

  @override
  String get boardFilePhotosTitle => 'Incluir as fotos?';

  @override
  String boardFilePhotosBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'O arquivo terá $count fotos próprias, contando as das pranchas ligadas.',
      one: 'O arquivo terá 1 foto própria, contando as das pranchas ligadas.',
    );
    return '$_temp0 Ele não tem senha: quem o receber poderá ver as fotos. Sem as fotos, os cards ficam só com o texto e o pictograma.';
  }

  @override
  String get boardFilePhotosInclude => 'Incluir fotos';

  @override
  String get boardFilePhotosExclude => 'Sem fotos';

  @override
  String get boardFilePhotosTooLargeBody =>
      'Com as fotos, o arquivo passa do limite de 40 MB. Você pode exportar sem as fotos.';

  @override
  String get boardFilePhotosLicense =>
      'As fotos deste arquivo foram feitas ou escolhidas por quem criou as pranchas. Não são pictogramas do ARASAAC e não estão sob a licença do ARASAAC.';

  @override
  String get pdfPhotosNotice =>
      'As fotografias incorporadas pelo usuário são conteúdos independentes e não fazem parte dos recursos do ARASAAC.';

  @override
  String get pdfMissingImagesTitle => 'Faltam imagens';

  @override
  String pdfMissingImagesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cards sairão sem a imagem: há fotos que não estão no aparelho ou pictogramas que não puderam ser baixados.',
      one: '1 card sairá sem a imagem: a foto não está no aparelho ou o pictograma não pôde ser baixado.',
    );
    return '$_temp0';
  }
}
