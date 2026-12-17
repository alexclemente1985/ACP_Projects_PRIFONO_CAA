// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Privox';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Try again';

  @override
  String get themeSectionTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageAutomatic => 'Automatic';

  @override
  String get languageHelp =>
      'The language applies to the app, the pictogram search and the voice.';

  @override
  String get creditsButton => 'About and credits';

  @override
  String settingsVersion(String version, int build) {
    return 'Version $version ($build)';
  }

  @override
  String get boardsTitle => 'Boards';

  @override
  String get boardsEmptyTitle => 'No boards yet';

  @override
  String get boardsEmptyMessage => 'Create your first communication board.';

  @override
  String get boardsEmptyAction => 'Create first board';

  @override
  String get boardsLoadError => 'Could not load the boards.';

  @override
  String get boardNew => 'New board';

  @override
  String get boardEdit => 'Edit';

  @override
  String get boardDelete => 'Delete';

  @override
  String get boardMoreOptions => 'More options';

  @override
  String boardGridSummary(int columns, int rows) {
    String _temp0 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns columns',
      one: '1 column',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows rows',
      one: '1 row',
    );
    return '$_temp0 × $_temp1';
  }

  @override
  String get boardActionFailed =>
      'Could not complete the action. Please try again.';

  @override
  String boardGridTooSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return 'Remove $_temp0 before making the grid smaller.';
  }

  @override
  String get boardEmptyHint => 'Tap + to add the first card.';

  @override
  String boardFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'all $count positions are taken',
      one: 'the only position is taken',
    );
    return 'Board full: $_temp0. Enlarge the grid or free up positions to add more.';
  }

  @override
  String get boardCardsLoadError => 'Could not load the cards.';

  @override
  String get cardAdd => 'Add card';

  @override
  String cardAddAt(int row, int column) {
    return 'Add card in row $row, column $column';
  }

  @override
  String get cardEditorNewTitle => 'New card';

  @override
  String get cardEditorEditTitle => 'Edit card';

  @override
  String get cardLabelLabel => 'Card text';

  @override
  String get cardLabelRequired => 'Write the card text.';

  @override
  String get cardSpeechLabel => 'Spoken text (optional)';

  @override
  String get cardSpeechHelper => 'If left empty, the app says the card text.';

  @override
  String get cardSaving => 'Saving…';

  @override
  String get cardSymbolChoose => 'Choose pictogram';

  @override
  String get cardSymbolChange => 'Change pictogram';

  @override
  String get cardSymbolRemove => 'Remove pictogram';

  @override
  String get cardSymbolDownloading => 'Downloading the pictogram…';

  @override
  String get cardSymbolFailedHint =>
      'Try again or remove the pictogram to save with text only.';

  @override
  String get cardClassSectionTitle => 'Word class';

  @override
  String get cardClassHelper =>
      'The card color follows the Fitzgerald Key. Choose the word class.';

  @override
  String get wordClassNone => 'None';

  @override
  String get wordClassPronoun => 'Pronoun';

  @override
  String get wordClassVerb => 'Verb';

  @override
  String get wordClassNoun => 'Noun';

  @override
  String get wordClassAdjective => 'Adjective';

  @override
  String get wordClassPreposition => 'Preposition or social word';

  @override
  String get wordClassQuestion => 'Question';

  @override
  String get wordClassNegation => 'Negation or urgent word';

  @override
  String get wordClassAdverb => 'Adverb';

  @override
  String get wordClassConjunction => 'Conjunction';

  @override
  String get wordClassDeterminer => 'Determiner';

  @override
  String get cardDelete => 'Delete card';

  @override
  String get cardDeleteTitle => 'Delete card?';

  @override
  String cardDeleteMessage(String label) {
    return 'The card “$label” will be deleted. This cannot be undone.';
  }

  @override
  String get boardFormNewTitle => 'New board';

  @override
  String get boardFormEditTitle => 'Edit board';

  @override
  String get boardFormNameLabel => 'Board name';

  @override
  String get boardFormNameRequired => 'Give the board a name.';

  @override
  String get boardFormColumns => 'Columns';

  @override
  String get boardFormRows => 'Rows';

  @override
  String get boardColumnsDecrease => 'Fewer columns';

  @override
  String get boardColumnsIncrease => 'More columns';

  @override
  String get boardRowsDecrease => 'Fewer rows';

  @override
  String get boardRowsIncrease => 'More rows';

  @override
  String boardFormShrinkBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'are $count cards',
      one: 'is 1 card',
    );
    return 'There $_temp0 in the last column or row. To make the grid smaller, clear that space first.';
  }

  @override
  String get boardDeleteTitle => 'Delete board?';

  @override
  String boardDeleteMessage(String name) {
    return 'The board “$name” and all its cards will be deleted. This cannot be undone.';
  }

  @override
  String get searchTitle => 'Search pictograms';

  @override
  String get searchHint => 'Type a word';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchLoading => 'Searching';

  @override
  String get searchIdleMessage => 'Type a word to search for pictograms.';

  @override
  String searchEmptyMessage(String query) {
    return 'No pictogram found for “$query”.';
  }

  @override
  String get searchErrorOffline =>
      'No internet connection. Check the network and try again.';

  @override
  String get searchErrorTimeout =>
      'The search took too long. Please try again.';

  @override
  String get searchErrorServer =>
      'The pictogram service is unavailable right now.';

  @override
  String get searchErrorGeneric =>
      'Could not read the response from the pictogram service.';

  @override
  String get searchRetry => 'Try again';

  @override
  String get imageUnavailable => 'Image unavailable';

  @override
  String get speechVoiceMissing =>
      'There is no English voice on this device. Install one in the device voice settings.';

  @override
  String get speechFailed => 'Could not speak right now. Please try again.';

  @override
  String get attributionShort =>
      'Pictograms: ARASAAC (Government of Aragon), CC BY-NC-SA license. Tap to see the credits.';

  @override
  String get creditsTitle => 'About and credits';

  @override
  String get creditsArasaacTitle => 'Pictograms';

  @override
  String get creditsArasaacBody =>
      'The pictographic symbols used are the property of the Government of Aragon and were created by Sergio Palao for ARASAAC (https://arasaac.org), which distributes them under a Creative Commons license (BY-NC-SA).';

  @override
  String get creditsArasaacTerms =>
      'The pictograms are for non-commercial use. When sharing pictograms or boards made with them, keep the attribution to ARASAAC and use the same license (CC BY-NC-SA).';

  @override
  String get creditsPrivacyTitle => 'Search privacy';

  @override
  String get creditsPrivacyBody =>
      'When you search for pictograms, the word you type and the device IP address are sent to the ARASAAC servers. The app does not send personal data and has no accounts. The pictograms you choose are saved on the device so the app works offline.';

  @override
  String get aboutTagline =>
      'Free communication boards, no account and no ads.';

  @override
  String get aboutMakersTitle => 'Who makes Privox';

  @override
  String aboutMadeBy(String url) {
    return 'Developed by ACP Projects ($url).';
  }

  @override
  String aboutClinic(String url) {
    return 'In partnership with the PRIFONO clinic, by speech-language pathologist Priscilla de Sá CRFa 1-16134 ($url).';
  }

  @override
  String get aboutPolicyTitle => 'Privacy policy';

  @override
  String get aboutPolicyBody => 'The full privacy policy is at this address:';

  @override
  String get sentenceBarLabel => 'Sentence';

  @override
  String get sentenceHint => 'Tap the cards to build a sentence.';

  @override
  String get sentenceSpeak => 'Say the sentence';

  @override
  String get sentenceDeleteLast => 'Delete the last word';

  @override
  String get sentenceClear => 'Clear the sentence';

  @override
  String get editLockEnter => 'Enter edit mode. Press and hold to unlock.';

  @override
  String get editLockLeave => 'Leave edit mode';

  @override
  String get editLockHoldHint => 'Hold the lock for 1.5 seconds to edit.';

  @override
  String get editModeHint => 'Edit mode: tap a card to edit it.';

  @override
  String get boardEmptyUseHint =>
      'This board is empty. Hold the lock for 1.5 seconds to add cards.';

  @override
  String get cardLinkTitle => 'Open another board when tapped';

  @override
  String get cardLinkNone => 'None (the card only speaks)';

  @override
  String get cardLinkEmpty =>
      'Create another board to be able to link this card to it.';

  @override
  String get cardOpensBoardHint => 'Opens another board';

  @override
  String get sentenceChipHint =>
      'Tap to remove or move. Press and hold, then drag to rearrange.';

  @override
  String get sentenceChipUntitled => 'Word without text';

  @override
  String get sentenceRemoveWord => 'Remove from sentence';

  @override
  String get sentenceMoveLeft => 'Move left';

  @override
  String get sentenceMoveRight => 'Move right';

  @override
  String get pinSectionTitle => 'Edit protection';

  @override
  String get pinSectionHelp =>
      'With a PIN, entering edit mode requires typing 4 numbers. This keeps children from changing the boards.';

  @override
  String get pinSwitchTitle => 'Ask for a PIN to edit';

  @override
  String get pinOn => 'On';

  @override
  String get pinOff => 'Off';

  @override
  String get pinChange => 'Change PIN';

  @override
  String get pinEnterTitle => 'Enter the PIN';

  @override
  String get pinWrong => 'Wrong PIN. Please try again.';

  @override
  String get pinForgot => 'I forgot the PIN';

  @override
  String get pinSetupTitle => 'Choose a 4-number PIN';

  @override
  String get pinSetupHelp =>
      'Write the PIN down somewhere safe. If you forget it, a multiplication problem unlocks editing.';

  @override
  String get pinConfirmTitle => 'Enter the PIN again';

  @override
  String get pinMismatch => 'The PINs do not match. Choose again.';

  @override
  String get pinSaved => 'PIN turned on.';

  @override
  String get pinChanged => 'PIN changed.';

  @override
  String get pinRemoved => 'PIN turned off.';

  @override
  String get pinSaveFailed => 'Could not save the PIN. Please try again.';

  @override
  String get pinBackspace => 'Delete the last number';

  @override
  String pinDotsLabel(int filled, int total) {
    return '$filled of $total numbers entered';
  }

  @override
  String get pinForgotTitle => 'I forgot the PIN';

  @override
  String pinForgotQuestion(int a, int b) {
    return 'To unlock editing, solve this: what is $a × $b?';
  }

  @override
  String get pinForgotAnswer => 'Answer';

  @override
  String get pinForgotWrong => 'Wrong answer. Here is another problem.';

  @override
  String get pinForgotConfirm => 'Unlock';

  @override
  String get commonLoading => 'Loading';

  @override
  String get editLockTapHint => 'see how to unlock';

  @override
  String get editLockLongPressHint => 'unlock editing';

  @override
  String get editModeOnAnnounce => 'Edit mode on.';

  @override
  String get editModeOffAnnounce => 'Edit mode off.';

  @override
  String boardMoreOptionsFor(String name) {
    return 'More options for $name';
  }

  @override
  String get splashSkipHint => 'Tap to skip the intro.';

  @override
  String boardFormCellTooSmall(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max columns',
      one: '1 column',
    );
    return 'On this device, with more than $_temp0 the cards get too small to tap easily. Consider using fewer columns.';
  }

  @override
  String get editIdleSectionTitle => 'Automatic edit lock';

  @override
  String get editIdleHelp =>
      'After this much time without touching the screen, edit mode locks by itself and the app goes back to use mode.';

  @override
  String get editIdleOff => 'Never';

  @override
  String editIdleMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get editIdleLockedNotice => 'Editing locked due to inactivity.';

  @override
  String get cardMove => 'Move…';

  @override
  String get cardMoveTitle => 'Move card';

  @override
  String cardMoveRowOf(int row, int total) {
    return 'Row $row of $total';
  }

  @override
  String cardMoveColumnOf(int column, int total) {
    return 'Column $column of $total';
  }

  @override
  String get cardMoveRowPrev => 'Previous row (up)';

  @override
  String get cardMoveRowNext => 'Next row (down)';

  @override
  String get cardMoveColumnPrev => 'Previous column (left)';

  @override
  String get cardMoveColumnNext => 'Next column (right)';

  @override
  String cardMoveWillMove(int row, int column) {
    return 'Moves to row $row, column $column.';
  }

  @override
  String cardMoveWillSwap(String label) {
    return 'Swaps places with “$label”.';
  }

  @override
  String get cardMoveBlocked => 'It doesn’t fit there.';

  @override
  String get cardMoveUnchanged => 'Already in this position.';

  @override
  String get cardMoveConfirm => 'Move';

  @override
  String get cardMoveDone => 'Card moved.';

  @override
  String get cardSwapDone => 'Cards swapped.';

  @override
  String get cardSizeTitle => 'Card size';

  @override
  String get cardSizeHelp =>
      'The card grows to the right and downward, only over blank positions. The size applies when you save.';

  @override
  String cardSizeSummary(int width, int height) {
    return 'Size: $width × $height positions (width × height).';
  }

  @override
  String get cardSizeNoRoomRight => 'There is no room to grow to the right.';

  @override
  String get cardSizeNoRoomBelow => 'There is no room to grow downward.';

  @override
  String cardSizeWidthOf(int current, int total) {
    return 'Width: $current of $total';
  }

  @override
  String cardSizeHeightOf(int current, int total) {
    return 'Height: $current of $total';
  }

  @override
  String get cardSizeWidthDecrease => 'Decrease width';

  @override
  String get cardSizeWidthIncrease => 'Increase width';

  @override
  String get cardSizeHeightDecrease => 'Decrease height';

  @override
  String get cardSizeHeightIncrease => 'Increase height';

  @override
  String get cardSizeNotFit =>
      'The chosen size no longer fits. Adjust it and save again.';

  @override
  String get boardPrint => 'Print';

  @override
  String get boardSharePdf => 'Share PDF';

  @override
  String get pdfPreparing => 'Preparing the PDF…';

  @override
  String get pdfEmptyBoard =>
      'This board has no cards yet. Add a card before creating the PDF.';

  @override
  String get pdfFailed => 'Couldn’t create the PDF. Please try again.';

  @override
  String get pdfMissingTitle => 'Missing pictograms';

  @override
  String pdfMissingMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Couldn’t download $count pictograms. Check your connection. If you continue, those cards will have no pictures.',
      one: 'Couldn’t download 1 pictogram. Check your connection. If you continue, that card will have no picture.',
    );
    return '$_temp0';
  }

  @override
  String get pdfMissingContinue => 'Continue anyway';

  @override
  String get creditsLicenses => 'Licenses';

  @override
  String get boardExportFile => 'Export file';

  @override
  String get boardFilesSectionTitle => 'Board file';

  @override
  String get boardFilesExportAll => 'Export all boards';

  @override
  String get boardFilesImport => 'Import boards';

  @override
  String boardFileSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'File saved with $count boards.',
      one: 'File saved with 1 board.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileNothingToExport => 'There are no boards to export yet.';

  @override
  String get boardFileExportFailed =>
      'Couldn’t save the file. Please try again.';

  @override
  String get boardFileImporting => 'Importing boards…';

  @override
  String boardFileImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boards imported.',
      one: '1 board imported.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileInvalid =>
      'This file isn’t a Privox board file, or it is damaged.';

  @override
  String get boardFileNewer =>
      'This file was created by a newer version of Privox. Please update the app.';

  @override
  String get boardFileTooLarge => 'The file is too large.';

  @override
  String get boardFileImportFailed => 'Couldn’t import. Nothing was changed.';

  @override
  String boardFileMissingMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Couldn’t download $count pictograms. Check your connection. If you import anyway, the cards will have no pictures; creating the board’s PDF while online downloads what is missing.',
      one: 'Couldn’t download 1 pictogram. Check your connection. If you import anyway, the card will have no picture; creating the board’s PDF while online downloads what is missing.',
    );
    return '$_temp0';
  }

  @override
  String get boardFileMissingContinue => 'Import anyway';

  @override
  String get sentenceSpeakShort => 'Speak';

  @override
  String get settingsSentenceBarSection => 'Sentence bar';

  @override
  String get settingsSentenceBarFullWidth => 'Use the full screen width';

  @override
  String get settingsSentenceBarFullWidthHelp =>
      'With the phone upright, the sentence takes a whole line, with larger pictures, and the buttons go below.';

  @override
  String get cardImageSectionTitle => 'Image';

  @override
  String get cardPhotoChoose => 'Photo';

  @override
  String get cardPhotoChange => 'Change photo';

  @override
  String get cardPhotoRemove => 'Remove photo';

  @override
  String get cardPhotoSourceTitle => 'Card photo';

  @override
  String get cardPhotoTake => 'Take a photo';

  @override
  String get cardPhotoGallery => 'Choose from gallery';

  @override
  String get cardPhotoProcessing => 'Preparing the photo…';

  @override
  String get cardPhotoReady => 'Photo added to the card.';

  @override
  String get photoErrorTooLarge =>
      'This image is too large. Choose another one.';

  @override
  String get photoErrorUnreadable =>
      'This image could not be read. Choose another one.';

  @override
  String get photoErrorPickerFailed =>
      'The camera or the gallery could not be opened. Try again.';

  @override
  String get photoErrorSaveFailed =>
      'The photo could not be saved on the device. Check that there is free space.';

  @override
  String get photoNoticeTitle => 'Photos stay on this device';

  @override
  String get photoNoticeBody =>
      'Card photos are kept only here, and ACP Projects does not receive them. If the device is lost or breaks, they are lost with it. To keep them safe, export the boards and store the file outside the device.\n\nOnly use photos you have the right to use. If people can be recognized, get their permission, or their guardian\'s, before using or sharing the photo.';

  @override
  String get photoNoticeOk => 'Got it';

  @override
  String get photoSizeNoticeTitle => 'Many photos stored';

  @override
  String photoSizeNoticeBody(int megabytes) {
    return 'Photos already take up $megabytes MB. Near 25 MB, Android\'s automatic backup stops working. Export the boards and store the file outside the device.';
  }

  @override
  String get boardFilePhotosTitle => 'Include the photos?';

  @override
  String boardFilePhotosBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The file will have $count own photos, counting those on linked boards.',
      one: 'The file will have 1 own photo, counting those on linked boards.',
    );
    return '$_temp0 It has no password: anyone who receives it can see the photos. Without the photos, cards keep only the text and the pictogram.';
  }

  @override
  String get boardFilePhotosInclude => 'Include photos';

  @override
  String get boardFilePhotosExclude => 'No photos';

  @override
  String get boardFilePhotosTooLargeBody =>
      'With the photos, the file goes over the 40 MB limit. You can export it without the photos.';

  @override
  String get boardFilePhotosLicense =>
      'The photos in this file were taken or chosen by whoever created the boards. They are not ARASAAC pictograms and are not under the ARASAAC license.';

  @override
  String get pdfPhotosNotice =>
      'Photographs added by the user are independent content and are not part of the ARASAAC resources.';

  @override
  String get pdfMissingImagesTitle => 'Missing images';

  @override
  String pdfMissingImagesMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cards will have no picture: some photos are not on this device or some pictograms could not be downloaded.',
      one: '1 card will have no picture: the photo is not on this device or the pictogram could not be downloaded.',
    );
    return '$_temp0';
  }

  @override
  String boardsTitleWithProfile(String name) {
    return 'Boards · $name';
  }

  @override
  String get profileDefaultName => 'Profile 1';

  @override
  String get profilesTitle => 'Profiles';

  @override
  String get profilesButtonHint => 'Switch, create, rename or delete profiles';

  @override
  String get profileInUse => 'In use';

  @override
  String profileInUseAnnounce(String name) {
    return 'In use: $name.';
  }

  @override
  String get profileNew => 'New profile';

  @override
  String get profileRename => 'Rename profile';

  @override
  String get profileDelete => 'Delete profile';

  @override
  String get profileNameLabel => 'Profile name or code';

  @override
  String get profileNameHelp =>
      'Use only a name or code, like “Home” or “A1”. Do not use personal data, such as a person’s full name.';

  @override
  String get profileNameRequired => 'Give the profile a name.';

  @override
  String get profileDeleteTitle => 'Delete profile?';

  @override
  String profileDeleteMessage(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count boards and the cards on them will be deleted too.',
      one: 'Its board and the cards on it will be deleted too.',
      zero: 'It has no boards.',
    );
    return 'The profile “$name” will be deleted. $_temp0 This cannot be undone.';
  }

  @override
  String get profileDeleteLast => 'The last profile cannot be deleted.';

  @override
  String boardFilesExportAllProfile(String name) {
    return 'Export all boards in “$name”';
  }

  @override
  String get commonClose => 'Close';

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialPrevious => 'Back';

  @override
  String tutorialStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get tutorialHelpTooltip => 'Help: how to use Privox';

  @override
  String get tutorialSettingsButton => 'View the tutorial';

  @override
  String get tutorialStep1Title => 'Tap to speak';

  @override
  String get tutorialStep2Title => 'Build your sentence';

  @override
  String get tutorialStep3Title => 'Protect edit mode';

  @override
  String get tutorialStep4Title => 'Create and organize';

  @override
  String get tutorialStep5Title => 'Print and keep';

  @override
  String get tutorialStep6Title => 'Make Privox yours';

  @override
  String get updateAvailable => 'A new version of Privox is available.';

  @override
  String get updateNow => 'Update';

  @override
  String get updateNotNow => 'Not now';

  @override
  String get updateDownloading =>
      'Downloading the update. You can keep using the app.';

  @override
  String get updateReady => 'Update downloaded. Restart Privox to finish.';

  @override
  String get updateRestart => 'Restart';

  @override
  String get updateLater => 'Later';

  @override
  String get updateFailed =>
      'Could not update now. You can also update from the Play Store.';

  @override
  String get backupMenu => 'Back up all profiles';

  @override
  String backupBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The file will have the names of the $count profiles and each one’s boards.',
      one: 'The file will have the profile’s name and its boards.',
    );
    return '$_temp0 It has no password: keep it somewhere safe. To restore it, use “Import boards”.';
  }

  @override
  String backupPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'There are $count photos of your own. Without them, the cards come back with only the text and pictogram.',
      one: 'There is 1 photo of your own. Without it, the card comes back with only the text and pictogram.',
    );
    return '$_temp0';
  }

  @override
  String get backupSave => 'Save backup';

  @override
  String get backupTooLargeBody =>
      'With the photos, the backup is over the size limit. Without them, the cards come back with only the text and pictogram.';

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Backup saved with $count profiles.',
      one: 'Backup saved with 1 profile.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreTitle => 'Restore backup?';

  @override
  String backupRestoreBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This file has $count profiles.',
      one: 'This file has 1 profile.',
    );
    return '$_temp0 The profiles and boards will be added. Nothing already on this device is deleted.';
  }

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupRestoring => 'Restoring the backup…';

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profiles restored.',
      one: '1 profile restored.',
    );
    return '$_temp0';
  }

  @override
  String get updateIndicator =>
      'A new version of Privox is available. Update it in edit mode.';

  @override
  String get tutorialStart => 'Start using';

  @override
  String get tutorialStep1Subtitle => 'One tap is enough to communicate.';

  @override
  String get tutorialStep1Item1Title => 'Tap a card';

  @override
  String get tutorialStep1Item1Body =>
      'Privox says the word and adds the card to the sentence bar at the top.';

  @override
  String get tutorialStep1Item2Title => 'Explore other boards';

  @override
  String get tutorialStep1Item2Body =>
      'Some cards open another board after the word is spoken.';

  @override
  String get tutorialStep2Subtitle =>
      'The cards you tap appear in the sentence bar.';

  @override
  String get tutorialStep2Item1Title => 'Hear the whole sentence';

  @override
  String get tutorialStep2Item1Body =>
      'Tap the speak button to hear every card in the bar.';

  @override
  String get tutorialStep2Item2Title => 'Delete with control';

  @override
  String get tutorialStep2Item2Body =>
      'Delete just the last word or clear the whole sentence.';

  @override
  String get tutorialStep2Item3Title => 'Change the order';

  @override
  String get tutorialStep2Item3Body =>
      'Drag the cards in the bar to rearrange the sentence.';

  @override
  String get tutorialStep3Subtitle =>
      'Only whoever unlocks can create or edit.';

  @override
  String get tutorialStep3Item1Title => 'Without a PIN';

  @override
  String get tutorialStep3Item1Body =>
      'Hold the lock for 1.5 seconds to enter edit mode.';

  @override
  String get tutorialStep3Item2Title => 'With a PIN';

  @override
  String get tutorialStep3Item2Body =>
      'Tap the lock and enter the code set in Settings.';

  @override
  String get tutorialStep3Item3Title => 'Automatic lock';

  @override
  String get tutorialStep3Item3Body =>
      'Editing locks after a while without touches or when the app goes to the background.';

  @override
  String get tutorialStep4Subtitle =>
      'In edit mode, make your cards and boards your own.';

  @override
  String get tutorialStep4Item1Title => 'Create a card';

  @override
  String get tutorialStep4Item1Body =>
      'Tap + and use text, an ARASAAC pictogram or a photo. Choose the color and size too.';

  @override
  String get tutorialStep4Item2Title => 'Edit and move';

  @override
  String get tutorialStep4Item2Body =>
      'Tap the card to edit it. Press and drag to move it; drop it on another card to swap the two.';

  @override
  String get tutorialStep4Item3Title => 'With a screen reader';

  @override
  String get tutorialStep4Item3Body =>
      'Use the “Move…” button in the editor to change the card\'s position.';

  @override
  String get tutorialStep5Subtitle =>
      'Share your boards and keep a safety copy.';

  @override
  String get tutorialStep5Item1Title => 'In each board\'s menu';

  @override
  String get tutorialStep5Item1Body =>
      'Print, share as PDF or export the board file.';

  @override
  String get tutorialStep5Item2Title => 'In the board list';

  @override
  String get tutorialStep5Item2Body =>
      'Export all boards of the profile or import a file. Importing only adds content.';

  @override
  String get tutorialStep5Item3Title => 'Make a safety copy';

  @override
  String get tutorialStep5Item3Body =>
      'Save the “Backup of all profiles” and keep the file outside the device.';

  @override
  String get tutorialStep6Subtitle =>
      'Profiles, preferences and help in one place.';

  @override
  String get tutorialStep6Item1Title => 'One profile for each person';

  @override
  String get tutorialStep6Item1Body =>
      'In edit mode, tap the list title to switch or create profiles. Use only a name or code, no personal data.';

  @override
  String get tutorialStep6Item2Title => 'Your preferences';

  @override
  String get tutorialStep6Item2Body =>
      'In Settings, set up theme, PIN, automatic lock and language.';

  @override
  String get tutorialStep6Item3Title => 'Help always at hand';

  @override
  String get tutorialStep6Item3Body =>
      'Tap ? to open this tutorial whenever you want.';

  @override
  String get tutorialStep6Item4Title => 'Updates';

  @override
  String get tutorialStep6Item4Body =>
      'An icon at the top of the screen tells you about a new version. Update it in edit mode.';

  @override
  String get tutorialWelcomeTitle => 'Hello!\nGreat to have you here.';

  @override
  String get tutorialWelcomeSubtitle =>
      'Privox helps you communicate with pictures, words and voice.';

  @override
  String get tutorialWelcomeCardTitle => 'Shall we start, at your own pace?';

  @override
  String get tutorialWelcomeCardBody =>
      'This tutorial shows the first steps. You can go back and review each explanation.';

  @override
  String get tutorialWelcomeButton => 'Discover Privox';
}
