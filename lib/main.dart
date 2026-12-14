import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/library_maintenance.dart';
import 'package:prifono_caa/core/db/app_database.dart';
import 'package:prifono_caa/features/board_file/data/system_board_file_io.dart';
import 'package:prifono_caa/features/board_pdf/data/font_licenses.dart';
import 'package:prifono_caa/features/board_pdf/data/printing_board_pdf_output.dart';
import 'package:prifono_caa/features/boards/data/sqlite_board_repository.dart';
import 'package:prifono_caa/features/photos/data/image_picker_photo_picker.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/profiles/presentation/profiles_controller.dart';
import 'package:prifono_caa/features/settings/data/sqlite_settings_repository.dart';
import 'package:prifono_caa/features/settings/domain/app_language.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/speech/data/flutter_tts_speech_service.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/update/data/play_app_updater.dart';
import 'package:prifono_caa/features/update/data/silent_app_updater.dart';
import 'package:prifono_caa/features/update/presentation/update_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A fonte embutida no PDF aparece na tela de licenças (ADR-053).
  registerFontLicenses();

  final database = await AppDatabase.open();
  // Sem escolha gravada, o idioma segue o aparelho (ADR-034).
  final settings = SettingsController(
    repository: SqliteSettingsRepository(database.db),
    defaultLanguage: AppLanguage.system,
    deviceLocales: WidgetsBinding.instance.platformDispatcher.locales,
    // A primeira abertura mostra o tutorial (ADR-069).
    showTutorialOnFirstRun: true,
  );
  // Carregar antes do primeiro frame evita o tema "piscar" ao abrir.
  await settings.load();

  final supportDir = await getApplicationSupportDirectory();
  // Busca e voz leem o idioma em uso a cada uso: trocar nos Ajustes vale já.
  final symbols = ArasaacProvider(
    localeSource: () => settings.effectiveLanguage.arasaacCode,
  );
  final symbolImages = SymbolImageStore(
    root: Directory(p.join(supportDir.path, SymbolImageStore.folderName)),
    provider: symbols,
  );

  final speech = FlutterTtsSpeechService(
    languageSource: () => settings.effectiveLanguage.ttsLanguage,
  );
  // Aquece a voz na abertura: o primeiro toque num card não espera o motor.
  unawaited(speech.warmUp());

  // Android 15 ou anterior: seletor de fotos novo do sistema, quando houver.
  ImagePickerPhotoPicker.useAndroidPhotoPicker();

  final boards = SqliteBoardRepository(database.db);
  // Antes do primeiro frame: a lista já abre no perfil em uso.
  final profiles = ProfilesController(repository: boards, settings: settings);
  await profiles.load();
  final photos = PhotoStore(
    root: Directory(p.join(supportDir.path, PhotoStore.folderName)),
  );
  // Em segundo plano: a abertura do app não espera (ADR-061).
  unawaited(
    LibraryMaintenance(
      boards: boards,
      symbols: symbolImages,
      photos: photos,
    ).run(),
  );

  runApp(
    AppScope(
      settings: settings,
      boards: boards,
      profiles: profiles,
      symbols: symbols,
      symbolImages: symbolImages,
      speech: speech,
      pdfOutput: const PrintingBoardPdfOutput(),
      boardFiles: const SystemBoardFileIo(),
      photos: photos,
      photoPicker: ImagePickerPhotoPicker(),
      // Só no Android: é um recurso do Google Play (ADR-073). Nada é
      // consultado agora, só quando alguém entra no modo de edição.
      updates: UpdateController(
        updater: Platform.isAndroid
            ? const PlayAppUpdater()
            : const SilentAppUpdater(),
      ),
      child: const PrifonoApp(),
    ),
  );
}