// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Privox';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get themeSectionTitle => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get languageSectionTitle => 'Idioma';

  @override
  String get languageAutomatic => 'Automático';

  @override
  String get languageHelp =>
      'El idioma se aplica a la app, a la búsqueda de pictogramas y a la voz.';

  @override
  String get creditsButton => 'Acerca de y créditos';

  @override
  String settingsVersion(String version, int build) {
    return 'Versión $version ($build)';
  }

  @override
  String get boardsTitle => 'Tableros';

  @override
  String get boardsEmptyTitle => 'Todavía no hay tableros';

  @override
  String get boardsEmptyMessage => 'Crea tu primer tablero de comunicación.';

  @override
  String get boardsEmptyAction => 'Crear primer tablero';

  @override
  String get boardsLoadError => 'No se pudieron cargar los tableros.';

  @override
  String get boardNew => 'Nuevo tablero';

  @override
  String get boardEdit => 'Editar';

  @override
  String get boardDelete => 'Eliminar';

  @override
  String get boardMoreOptions => 'Más opciones';

  @override
  String boardGridSummary(int columns, int rows) {
    String _temp0 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns columnas',
      one: '1 columna',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows filas',
      one: '1 fila',
    );
    return '$_temp0 × $_temp1';
  }

  @override
  String get boardActionFailed =>
      'No se pudo completar la acción. Inténtalo de nuevo.';

  @override
  String boardGridTooSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarjetas',
      one: '1 tarjeta',
    );
    return 'Quita $_temp0 antes de reducir la cuadrícula.';
  }

  @override
  String get boardEmptyHint => 'Toca el + para añadir la primera tarjeta.';

  @override
  String boardFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'las $count posiciones están ocupadas',
      one: 'la única posición está ocupada',
    );
    return 'Tablero lleno: $_temp0. Aumenta la cuadrícula o libera posiciones para añadir más.';
  }

  @override
  String get boardCardsLoadError => 'No se pudieron cargar las tarjetas.';

  @override
  String get cardAdd => 'Añadir tarjeta';

  @override
  String cardAddAt(int row, int column) {
    return 'Añadir tarjeta en la fila $row, columna $column';
  }

  @override
  String get cardEditorNewTitle => 'Nueva tarjeta';

  @override
  String get cardEditorEditTitle => 'Editar tarjeta';

  @override
  String get cardLabelLabel => 'Texto de la tarjeta';

  @override
  String get cardLabelRequired => 'Escribe el texto de la tarjeta.';

  @override
  String get cardSpeechLabel => 'Texto hablado (opcional)';

  @override
  String get cardSpeechHelper =>
      'Si lo dejas vacío, la app dice el texto de la tarjeta.';

  @override
  String get cardSaving => 'Guardando…';

  @override
  String get cardSymbolChoose => 'Elegir pictograma';

  @override
  String get cardSymbolChange => 'Cambiar pictograma';

  @override
  String get cardSymbolRemove => 'Quitar pictograma';

  @override
  String get cardSymbolDownloading => 'Descargando el pictograma…';

  @override
  String get cardSymbolFailedHint =>
      'Inténtalo de nuevo o quita el pictograma para guardar solo con texto.';

  @override
  String get cardClassSectionTitle => 'Clase gramatical';

  @override
  String get cardClassHelper =>
      'El color de la tarjeta sigue el código de colores de Fitzgerald. Elige la clase de la palabra.';

  @override
  String get wordClassNone => 'Ninguna';

  @override
  String get wordClassPronoun => 'Pronombre';

  @override
  String get wordClassVerb => 'Verbo';

  @override
  String get wordClassNoun => 'Sustantivo';

  @override
  String get wordClassAdjective => 'Adjetivo';

  @override
  String get wordClassPreposition => 'Preposición o palabra social';

  @override
  String get wordClassQuestion => 'Pregunta';

  @override
  String get wordClassNegation => 'Negación o urgencia';

  @override
  String get wordClassAdverb => 'Adverbio';

  @override
  String get wordClassConjunction => 'Conjunción';

  @override
  String get wordClassDeterminer => 'Determinante';

  @override
  String get cardDelete => 'Eliminar tarjeta';

  @override
  String get cardDeleteTitle => '¿Eliminar tarjeta?';

  @override
  String cardDeleteMessage(String label) {
    return 'La tarjeta “$label” se eliminará. Esta acción no se puede deshacer.';
  }

  @override
  String get boardFormNewTitle => 'Nuevo tablero';

  @override
  String get boardFormEditTitle => 'Editar tablero';

  @override
  String get boardFormNameLabel => 'Nombre del tablero';

  @override
  String get boardFormNameRequired => 'Ponle un nombre al tablero.';

  @override
  String get boardFormColumns => 'Columnas';

  @override
  String get boardFormRows => 'Filas';

  @override
  String get boardColumnsDecrease => 'Reducir columnas';

  @override
  String get boardColumnsIncrease => 'Aumentar columnas';

  @override
  String get boardRowsDecrease => 'Reducir filas';

  @override
  String get boardRowsIncrease => 'Aumentar filas';

  @override
  String boardFormShrinkBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarjetas',
      one: '1 tarjeta',
    );
    return 'Hay $_temp0 en la última columna o fila. Para reducir más la cuadrícula, vacía ese espacio antes.';
  }

  @override
  String get boardDeleteTitle => '¿Eliminar tablero?';

  @override
  String boardDeleteMessage(String name) {
    return 'El tablero “$name” y todas sus tarjetas se eliminarán. Esta acción no se puede deshacer.';
  }

  @override
  String get searchTitle => 'Buscar pictogramas';

  @override
  String get searchHint => 'Escribe una palabra';

  @override
  String get searchClear => 'Borrar búsqueda';

  @override
  String get searchLoading => 'Buscando';

  @override
  String get searchIdleMessage =>
      'Escribe una palabra para buscar pictogramas.';

  @override
  String searchEmptyMessage(String query) {
    return 'No se encontró ningún pictograma para “$query”.';
  }

  @override
  String get searchErrorOffline =>
      'Sin conexión a internet. Comprueba la red e inténtalo de nuevo.';

  @override
  String get searchErrorTimeout =>
      'La búsqueda tardó demasiado. Inténtalo de nuevo.';

  @override
  String get searchErrorServer =>
      'El servicio de pictogramas no está disponible en este momento.';

  @override
  String get searchErrorGeneric =>
      'No se pudo leer la respuesta del servicio de pictogramas.';

  @override
  String get searchRetry => 'Reintentar';

  @override
  String get imageUnavailable => 'Imagen no disponible';

  @override
  String get speechVoiceMissing =>
      'No hay una voz en español en este dispositivo. Instala una en los ajustes de voz del dispositivo.';

  @override
  String get speechFailed => 'No se pudo hablar ahora. Inténtalo de nuevo.';

  @override
  String get attributionShort =>
      'Pictogramas: ARASAAC (Gobierno de Aragón), licencia CC BY-NC-SA. Toca para ver los créditos.';

  @override
  String get creditsTitle => 'Acerca de y créditos';

  @override
  String get creditsArasaacTitle => 'Pictogramas';

  @override
  String get creditsArasaacBody =>
      'Los símbolos pictográficos utilizados son propiedad del Gobierno de Aragón y han sido creados por Sergio Palao para ARASAAC (https://arasaac.org), que los distribuye bajo licencia Creative Commons (BY-NC-SA).';

  @override
  String get creditsArasaacTerms =>
      'Los pictogramas son para uso no comercial. Al compartir pictogramas o tableros hechos con ellos, mantén la atribución a ARASAAC y usa la misma licencia (CC BY-NC-SA).';

  @override
  String get creditsPrivacyTitle => 'Privacidad de la búsqueda';

  @override
  String get creditsPrivacyBody =>
      'Al buscar pictogramas, la palabra escrita y la dirección IP del dispositivo se envían a los servidores de ARASAAC. La app no envía datos personales ni usa cuenta. Los pictogramas que eliges se guardan en el dispositivo para funcionar sin internet.';

  @override
  String get aboutTagline =>
      'Tableros de comunicación gratuitos, sin cuenta y sin anuncios.';

  @override
  String get aboutMakersTitle => 'Quién hace Privox';

  @override
  String aboutMadeBy(String url) {
    return 'Desarrollado por ACP Projects ($url).';
  }

  @override
  String aboutClinic(String url) {
    return 'En colaboración con la consulta PRIFONO, de la logopeda Priscilla de Sá CRFa 1-16134 ($url).';
  }

  @override
  String get aboutPolicyTitle => 'Política de privacidad';

  @override
  String get aboutPolicyBody =>
      'La política de privacidad completa está en esta dirección:';

  @override
  String get sentenceBarLabel => 'Frase';

  @override
  String get sentenceHint => 'Toca las tarjetas para formar una frase.';

  @override
  String get sentenceSpeak => 'Decir la frase';

  @override
  String get sentenceDeleteLast => 'Borrar la última palabra';

  @override
  String get sentenceClear => 'Borrar la frase';

  @override
  String get editLockEnter =>
      'Entrar en el modo de edición. Mantén pulsado para desbloquear.';

  @override
  String get editLockLeave => 'Salir del modo de edición';

  @override
  String get editLockHoldHint =>
      'Mantén pulsado el candado 1,5 segundos para editar.';

  @override
  String get editModeHint => 'Modo de edición: toca una tarjeta para editarla.';

  @override
  String get boardEmptyUseHint =>
      'Este tablero está vacío. Mantén pulsado el candado 1,5 segundos para añadir tarjetas.';

  @override
  String get cardLinkTitle => 'Abrir otro tablero al tocar';

  @override
  String get cardLinkNone => 'Ninguno (la tarjeta solo habla)';

  @override
  String get cardLinkEmpty =>
      'Crea otro tablero para poder enlazar esta tarjeta con él.';

  @override
  String get cardOpensBoardHint => 'Abre otro tablero';

  @override
  String get sentenceChipHint =>
      'Toca para quitar o mover. Mantén pulsado y arrastra para reorganizar.';

  @override
  String get sentenceChipUntitled => 'Palabra sin texto';

  @override
  String get sentenceRemoveWord => 'Quitar de la frase';

  @override
  String get sentenceMoveLeft => 'Mover a la izquierda';

  @override
  String get sentenceMoveRight => 'Mover a la derecha';

  @override
  String get pinSectionTitle => 'Protección de la edición';

  @override
  String get pinSectionHelp =>
      'Con PIN, entrar en el modo de edición exige escribir 4 números. Así los niños no pueden cambiar los tableros.';

  @override
  String get pinSwitchTitle => 'Pedir PIN para editar';

  @override
  String get pinOn => 'Activado';

  @override
  String get pinOff => 'Desactivado';

  @override
  String get pinChange => 'Cambiar PIN';

  @override
  String get pinEnterTitle => 'Escribe el PIN';

  @override
  String get pinWrong => 'PIN incorrecto. Inténtalo de nuevo.';

  @override
  String get pinForgot => 'He olvidado el PIN';

  @override
  String get pinSetupTitle => 'Elige un PIN de 4 números';

  @override
  String get pinSetupHelp =>
      'Apunta el PIN en un lugar seguro. Si lo olvidas, una multiplicación desbloquea la edición.';

  @override
  String get pinConfirmTitle => 'Escribe el PIN otra vez';

  @override
  String get pinMismatch => 'Los PIN no coinciden. Elige uno de nuevo.';

  @override
  String get pinSaved => 'PIN activado.';

  @override
  String get pinChanged => 'PIN cambiado.';

  @override
  String get pinRemoved => 'PIN desactivado.';

  @override
  String get pinSaveFailed => 'No se pudo guardar el PIN. Inténtalo de nuevo.';

  @override
  String get pinBackspace => 'Borrar el último número';

  @override
  String pinDotsLabel(int filled, int total) {
    return '$filled de $total números escritos';
  }

  @override
  String get pinForgotTitle => 'He olvidado el PIN';

  @override
  String pinForgotQuestion(int a, int b) {
    return 'Para desbloquear la edición, resuelve: ¿cuánto es $a × $b?';
  }

  @override
  String get pinForgotAnswer => 'Respuesta';

  @override
  String get pinForgotWrong => 'Respuesta incorrecta. Esta es otra cuenta.';

  @override
  String get pinForgotConfirm => 'Desbloquear';

  @override
  String get commonLoading => 'Cargando';

  @override
  String get editLockTapHint => 'ver cómo desbloquear';

  @override
  String get editLockLongPressHint => 'desbloquear la edición';

  @override
  String get editModeOnAnnounce => 'Modo de edición activado.';

  @override
  String get editModeOffAnnounce => 'Modo de edición desactivado.';

  @override
  String boardMoreOptionsFor(String name) {
    return 'Más opciones de $name';
  }

  @override
  String get splashSkipHint => 'Toca para omitir la introducción.';

  @override
  String boardFormCellTooSmall(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max columnas',
      one: '1 columna',
    );
    return 'En este dispositivo, con más de $_temp0 las tarjetas quedan demasiado pequeñas para tocarlas con facilidad. Considera usar menos columnas.';
  }

  @override
  String get editIdleSectionTitle => 'Bloqueo automático de la edición';

  @override
  String get editIdleHelp =>
      'Si pasa este tiempo sin tocar la pantalla, el modo de edición se bloquea solo y la app vuelve al modo de uso.';

  @override
  String get editIdleOff => 'Nunca';

  @override
  String editIdleMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get editIdleLockedNotice => 'Edición bloqueada por inactividad.';

  @override
  String get cardMove => 'Mover…';

  @override
  String get cardMoveTitle => 'Mover tarjeta';

  @override
  String cardMoveRowOf(int row, int total) {
    return 'Fila $row de $total';
  }

  @override
  String cardMoveColumnOf(int column, int total) {
    return 'Columna $column de $total';
  }

  @override
  String get cardMoveRowPrev => 'Fila anterior (hacia arriba)';

  @override
  String get cardMoveRowNext => 'Fila siguiente (hacia abajo)';

  @override
  String get cardMoveColumnPrev => 'Columna anterior (hacia la izquierda)';

  @override
  String get cardMoveColumnNext => 'Columna siguiente (hacia la derecha)';

  @override
  String cardMoveWillMove(int row, int column) {
    return 'Va a la fila $row, columna $column.';
  }

  @override
  String cardMoveWillSwap(String label) {
    return 'Intercambia lugar con “$label”.';
  }

  @override
  String get cardMoveBlocked => 'No cabe ahí.';

  @override
  String get cardMoveUnchanged => 'Ya está en esta posición.';

  @override
  String get cardMoveConfirm => 'Mover';

  @override
  String get cardMoveDone => 'Tarjeta movida.';

  @override
  String get cardSwapDone => 'Tarjetas intercambiadas.';

  @override
  String get cardSizeTitle => 'Tamaño de la tarjeta';

  @override
  String get cardSizeHelp =>
      'La tarjeta crece hacia la derecha y hacia abajo, solo sobre posiciones en blanco. El tamaño vale al guardar.';

  @override
  String cardSizeSummary(int width, int height) {
    return 'Tamaño: $width × $height posiciones (ancho × alto).';
  }

  @override
  String get cardSizeNoRoomRight => 'No hay espacio para crecer a la derecha.';

  @override
  String get cardSizeNoRoomBelow => 'No hay espacio para crecer hacia abajo.';

  @override
  String cardSizeWidthOf(int current, int total) {
    return 'Ancho: $current de $total';
  }

  @override
  String cardSizeHeightOf(int current, int total) {
    return 'Alto: $current de $total';
  }

  @override
  String get cardSizeWidthDecrease => 'Reducir el ancho';

  @override
  String get cardSizeWidthIncrease => 'Aumentar el ancho';

  @override
  String get cardSizeHeightDecrease => 'Reducir el alto';

  @override
  String get cardSizeHeightIncrease => 'Aumentar el alto';

  @override
  String get cardSizeNotFit =>
      'El tamaño elegido ya no cabe. Ajústalo y guarda de nuevo.';

  @override
  String get boardPrint => 'Imprimir';

  @override
  String get boardSharePdf => 'Compartir PDF';

  @override
  String get pdfPreparing => 'Preparando el PDF…';

  @override
  String get pdfEmptyBoard =>
      'Este tablero todavía no tiene tarjetas. Añade una tarjeta antes de generar el PDF.';

  @override
  String get pdfFailed => 'No se pudo generar el PDF. Vuelve a intentarlo.';

  @override
  String get pdfMissingTitle => 'Faltan pictogramas';

  @override
  String pdfMissingMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se pudieron descargar $count pictogramas. Revisa la conexión. Si continúas, esas tarjetas saldrán sin las imágenes.',
      one: 'No se pudo descargar 1 pictograma. Revisa la conexión. Si continúas, esa tarjeta saldrá sin la imagen.',
    );
    return '$_temp0';
  }

  @override
  String get pdfMissingContinue => 'Continuar de todos modos';

  @override
  String get creditsLicenses => 'Licencias';

  @override
  String get boardExportFile => 'Exportar archivo';

  @override
  String get boardFilesSectionTitle => 'Archivo de tableros';

  @override
  String get boardFilesExportAll => 'Exportar todos los tableros';

  @override
  String get boardFilesImport => 'Importar tableros';

  @override
  String boardFileSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archivo guardado con $count tableros.',
      one: 'Archivo guardado con 1 tablero.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileNothingToExport =>
      'Todavía no hay tableros para exportar.';

  @override
  String get boardFileExportFailed =>
      'No se pudo guardar el archivo. Vuelve a intentarlo.';

  @override
  String get boardFileImporting => 'Importando los tableros…';

  @override
  String boardFileImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tableros importados.',
      one: '1 tablero importado.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileInvalid =>
      'Este archivo no es un archivo de tableros de Privox o está dañado.';

  @override
  String get boardFileNewer =>
      'Este archivo se creó con una versión más reciente de Privox. Actualiza la aplicación.';

  @override
  String get boardFileTooLarge => 'El archivo es demasiado grande.';

  @override
  String get boardFileImportFailed =>
      'No se pudo importar. No se ha cambiado nada.';

  @override
  String boardFileMissingMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se pudieron descargar $count pictogramas. Revisa la conexión. Si importas de todos modos, las tarjetas quedarán sin las imágenes; generar el PDF del tablero con conexión descarga lo que falte.',
      one: 'No se pudo descargar 1 pictograma. Revisa la conexión. Si importas de todos modos, la tarjeta quedará sin la imagen; generar el PDF del tablero con conexión descarga lo que falte.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileMissingContinue => 'Importar de todos modos';

  @override
  String get sentenceSpeakShort => 'Hablar';

  @override
  String get settingsSentenceBarSection => 'Barra de frase';

  @override
  String get settingsSentenceBarFullWidth =>
      'Usar todo el ancho de la pantalla';

  @override
  String get settingsSentenceBarFullWidthHelp =>
      'Con el teléfono en vertical, la frase ocupa una línea entera, con imágenes más grandes, y los botones quedan debajo.';

  @override
  String get cardImageSectionTitle => 'Imagen';

  @override
  String get cardPhotoChoose => 'Foto';

  @override
  String get cardPhotoChange => 'Cambiar foto';

  @override
  String get cardPhotoRemove => 'Quitar foto';

  @override
  String get cardPhotoSourceTitle => 'Foto de la tarjeta';

  @override
  String get cardPhotoTake => 'Hacer foto';

  @override
  String get cardPhotoGallery => 'Elegir de la galería';

  @override
  String get cardPhotoProcessing => 'Preparando la foto…';

  @override
  String get cardPhotoReady => 'Foto añadida a la tarjeta.';

  @override
  String get photoErrorTooLarge =>
      'Esta imagen es demasiado grande. Elige otra.';

  @override
  String get photoErrorUnreadable => 'No se pudo leer esta imagen. Elige otra.';

  @override
  String get photoErrorPickerFailed =>
      'No se pudo abrir la cámara o la galería. Vuelve a intentarlo.';

  @override
  String get photoErrorSaveFailed =>
      'No se pudo guardar la foto en el dispositivo. Comprueba que haya espacio libre.';

  @override
  String get photoNoticeTitle => 'Las fotos se quedan en este dispositivo';

  @override
  String get photoNoticeBody =>
      'Las fotos de las tarjetas se guardan solo aquí, y ACP Projects no las recibe. Si el dispositivo se pierde o se estropea, se pierden con él. Para no perderlas, exporta los tableros y guarda el archivo fuera del dispositivo.\n\nUsa solo fotos que tengas derecho a usar. Si aparecen personas identificables, pide su permiso, o el de su responsable, antes de usar o compartir la foto.';

  @override
  String get photoNoticeOk => 'Entendido';

  @override
  String get photoSizeNoticeTitle => 'Muchas fotos guardadas';

  @override
  String photoSizeNoticeBody(int megabytes) {
    return 'Las fotos ya ocupan $megabytes MB. Cerca de 25 MB, la copia de seguridad automática de Android deja de hacerse. Exporta los tableros y guarda el archivo fuera del dispositivo.';
  }

  @override
  String get boardFilePhotosTitle => '¿Incluir las fotos?';

  @override
  String boardFilePhotosBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'El archivo tendrá $count fotos propias, contando las de los tableros enlazados.',
      one: 'El archivo tendrá 1 foto propia, contando las de los tableros enlazados.',
    );
    return '$_temp0 No tiene contraseña: quien lo reciba podrá ver las fotos. Sin las fotos, las tarjetas quedan solo con el texto y el pictograma.';
  }

  @override
  String get boardFilePhotosInclude => 'Incluir fotos';

  @override
  String get boardFilePhotosExclude => 'Sin fotos';

  @override
  String get boardFilePhotosTooLargeBody =>
      'Con las fotos, el archivo supera el límite de 40 MB. Puedes exportarlo sin las fotos.';

  @override
  String get boardFilePhotosLicense =>
      'Las fotos de este archivo fueron hechas o elegidas por quien creó los tableros. No son pictogramas de ARASAAC y no están bajo la licencia de ARASAAC.';

  @override
  String get pdfPhotosNotice =>
      'Las fotografías incorporadas por el usuario son contenidos independientes y no forman parte de los recursos de ARASAAC.';

  @override
  String get pdfMissingImagesTitle => 'Faltan imágenes';

  @override
  String pdfMissingImagesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tarjetas saldrán sin la imagen: hay fotos que no están en el dispositivo o pictogramas que no se pudieron descargar.',
      one: '1 tarjeta saldrá sin la imagen: la foto no está en el dispositivo o no se pudo descargar el pictograma.',
    );
    return '$_temp0';
  }

  @override
  String boardsTitleWithProfile(String name) {
    return 'Tableros · $name';
  }

  @override
  String get profileDefaultName => 'Perfil 1';

  @override
  String get profilesTitle => 'Perfiles';

  @override
  String get profilesButtonHint =>
      'Cambiar, crear, renombrar o eliminar perfiles';

  @override
  String get profileInUse => 'En uso';

  @override
  String profileInUseAnnounce(String name) {
    return 'En uso: $name.';
  }

  @override
  String get profileNew => 'Nuevo perfil';

  @override
  String get profileRename => 'Renombrar perfil';

  @override
  String get profileDelete => 'Eliminar perfil';

  @override
  String get profileNameLabel => 'Nombre o código del perfil';

  @override
  String get profileNameHelp =>
      'Usa solo un nombre o código, como “Casa” o “A1”. No uses datos personales, como el nombre completo de una persona.';

  @override
  String get profileNameRequired => 'Ponle un nombre al perfil.';

  @override
  String get profileDeleteTitle => '¿Eliminar perfil?';

  @override
  String profileDeleteMessage(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sus $count tableros y las tarjetas de estos también se eliminarán.',
      one: 'Su tablero y las tarjetas de este también se eliminarán.',
      zero: 'No tiene tableros.',
    );
    return 'El perfil “$name” se eliminará. $_temp0 Esta acción no se puede deshacer.';
  }

  @override
  String get profileDeleteLast => 'El último perfil no se puede eliminar.';

  @override
  String boardFilesExportAllProfile(String name) {
    return 'Exportar todos los tableros de “$name”';
  }

  @override
  String get commonClose => 'Cerrar';

  @override
  String get tutorialSkip => 'Omitir';

  @override
  String get tutorialNext => 'Siguiente';

  @override
  String get tutorialPrevious => 'Atrás';

  @override
  String tutorialStepOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get tutorialHelpTooltip => 'Ayuda: cómo usar Privox';

  @override
  String get tutorialSettingsButton => 'Ver el tutorial';

  @override
  String get tutorialStep1Title => 'Toca para hablar';

  @override
  String get tutorialStep2Title => 'Forma tu frase';

  @override
  String get tutorialStep3Title => 'Protege el modo de edición';

  @override
  String get tutorialStep4Title => 'Crea y organiza';

  @override
  String get tutorialStep5Title => 'Imprime y guarda';

  @override
  String get tutorialStep6Title => 'Ajusta Privox a tu gusto';

  @override
  String get updateAvailable => 'Hay una versión nueva de Privox.';

  @override
  String get updateNow => 'Actualizar';

  @override
  String get updateNotNow => 'Ahora no';

  @override
  String get updateDownloading =>
      'Descargando la actualización. Puedes seguir usando la app.';

  @override
  String get updateReady =>
      'Actualización descargada. Reinicia Privox para terminar.';

  @override
  String get updateRestart => 'Reiniciar';

  @override
  String get updateLater => 'Más tarde';

  @override
  String get updateFailed =>
      'No se pudo actualizar ahora. También puedes actualizar desde Play Store.';

  @override
  String get backupMenu => 'Copia de seguridad de todos los perfiles';

  @override
  String backupBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'El archivo tendrá los nombres de los $count perfiles y los tableros de cada uno.',
      one: 'El archivo tendrá el nombre del perfil y sus tableros.',
    );
    return '$_temp0 No tiene contraseña: guárdalo en un lugar seguro. Para restaurar, usa “Importar tableros”.';
  }

  @override
  String backupPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Hay $count fotos propias. Sin ellas, las tarjetas vuelven solo con el texto y el pictograma.',
      one: 'Hay 1 foto propia. Sin ella, la tarjeta vuelve solo con el texto y el pictograma.',
    );
    return '$_temp0';
  }

  @override
  String get backupSave => 'Guardar copia';

  @override
  String get backupTooLargeBody =>
      'Con las fotos, la copia supera el límite de tamaño. Sin ellas, las tarjetas vuelven solo con el texto y el pictograma.';

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copia guardada con $count perfiles.',
      one: 'Copia guardada con 1 perfil.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreTitle => '¿Restaurar la copia?';

  @override
  String backupRestoreBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Este archivo tiene $count perfiles.',
      one: 'Este archivo tiene 1 perfil.',
    );
    return '$_temp0 Los perfiles y los tableros se añadirán. No se borra nada de lo que ya está en este dispositivo.';
  }

  @override
  String get backupRestore => 'Restaurar';

  @override
  String get backupRestoring => 'Restaurando la copia…';

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perfiles restaurados.',
      one: '1 perfil restaurado.',
    );
    return '$_temp0';
  }

  @override
  String get updateIndicator =>
      'Hay una versión nueva de Privox. Actualízala en el modo de edición.';

  @override
  String get tutorialStart => 'Empezar a usar';

  @override
  String get tutorialStep1Subtitle => 'Un toque basta para comunicarse.';

  @override
  String get tutorialStep1Item1Title => 'Toca una tarjeta';

  @override
  String get tutorialStep1Item1Body =>
      'Privox dice la palabra y añade la tarjeta a la barra de frase, arriba.';

  @override
  String get tutorialStep1Item2Title => 'Explora otros tableros';

  @override
  String get tutorialStep1Item2Body =>
      'Algunas tarjetas abren otro tablero después de decir la palabra.';

  @override
  String get tutorialStep2Subtitle =>
      'Las tarjetas que tocas aparecen en la barra de frase.';

  @override
  String get tutorialStep2Item1Title => 'Escucha la frase completa';

  @override
  String get tutorialStep2Item1Body =>
      'Toca el botón de hablar para oír todas las tarjetas de la barra.';

  @override
  String get tutorialStep2Item2Title => 'Borra con control';

  @override
  String get tutorialStep2Item2Body =>
      'Borra solo la última palabra o toda la frase.';

  @override
  String get tutorialStep2Item3Title => 'Cambia el orden';

  @override
  String get tutorialStep2Item3Body =>
      'Arrastra las tarjetas en la barra para reorganizar la frase.';

  @override
  String get tutorialStep3Subtitle =>
      'Solo quien desbloquea puede crear o editar.';

  @override
  String get tutorialStep3Item1Title => 'Sin PIN';

  @override
  String get tutorialStep3Item1Body =>
      'Mantén pulsado el candado 1,5 segundos para entrar en el modo de edición.';

  @override
  String get tutorialStep3Item2Title => 'Con PIN';

  @override
  String get tutorialStep3Item2Body =>
      'Toca el candado y escribe el código definido en Ajustes.';

  @override
  String get tutorialStep3Item3Title => 'Bloqueo automático';

  @override
  String get tutorialStep3Item3Body =>
      'La edición se bloquea tras un tiempo sin toques o cuando la app pasa a segundo plano.';

  @override
  String get tutorialStep4Subtitle =>
      'En el modo de edición, deja tus tarjetas y tableros a tu manera.';

  @override
  String get tutorialStep4Item1Title => 'Crea una tarjeta';

  @override
  String get tutorialStep4Item1Body =>
      'Toca + y usa texto, pictograma de ARASAAC o foto. Elige también el color y el tamaño.';

  @override
  String get tutorialStep4Item2Title => 'Edita y mueve';

  @override
  String get tutorialStep4Item2Body =>
      'Toca la tarjeta para editarla. Mantén pulsado y arrastra para moverla; suéltala sobre otra para intercambiarlas.';

  @override
  String get tutorialStep4Item3Title => 'Con lector de pantalla';

  @override
  String get tutorialStep4Item3Body =>
      'Usa el botón “Mover…” del editor para cambiar la tarjeta de posición.';

  @override
  String get tutorialStep5Subtitle =>
      'Comparte tus tableros y conserva una copia de seguridad.';

  @override
  String get tutorialStep5Item1Title => 'En el menú de cada tablero';

  @override
  String get tutorialStep5Item1Body =>
      'Imprime, comparte en PDF o exporta el archivo del tablero.';

  @override
  String get tutorialStep5Item2Title => 'En la lista de tableros';

  @override
  String get tutorialStep5Item2Body =>
      'Exporta todos los tableros del perfil o importa un archivo. Importar solo añade contenido.';

  @override
  String get tutorialStep5Item3Title => 'Haz una copia de seguridad';

  @override
  String get tutorialStep5Item3Body =>
      'Guarda la “Copia de todos los perfiles” y conserva el archivo fuera del dispositivo.';

  @override
  String get tutorialStep6Subtitle =>
      'Perfiles, preferencias y ayuda en un solo lugar.';

  @override
  String get tutorialStep6Item1Title => 'Un perfil para cada persona';

  @override
  String get tutorialStep6Item1Body =>
      'En el modo de edición, toca el título de la lista para cambiar o crear perfiles. Usa solo un nombre o código, sin datos personales.';

  @override
  String get tutorialStep6Item2Title => 'Tus preferencias';

  @override
  String get tutorialStep6Item2Body =>
      'En Ajustes, configura tema, PIN, bloqueo automático e idioma.';

  @override
  String get tutorialStep6Item3Title => 'Ayuda siempre disponible';

  @override
  String get tutorialStep6Item3Body =>
      'Toca ? para abrir este tutorial cuando quieras.';

  @override
  String get tutorialStep6Item4Title => 'Actualizaciones';

  @override
  String get tutorialStep6Item4Body =>
      'Un icono en la parte de arriba avisa de una versión nueva. Se actualiza en el modo de edición.';

  @override
  String get tutorialWelcomeTitle => '¡Hola!\nQué bueno tenerte aquí.';

  @override
  String get tutorialWelcomeSubtitle =>
      'Privox te ayuda a comunicarte con imágenes, palabras y voz.';

  @override
  String get tutorialWelcomeCardTitle => '¿Empezamos a tu ritmo?';

  @override
  String get tutorialWelcomeCardBody =>
      'Este tutorial muestra los primeros pasos. Puedes volver y repasar cada explicación.';

  @override
  String get tutorialWelcomeButton => 'Conocer Privox';
}
