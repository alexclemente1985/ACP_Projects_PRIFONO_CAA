import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:prifono_caa/features/board_file/data/silent_board_file_io.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/board_pdf/data/asset_board_pdf_renderer.dart';
import 'package:prifono_caa/features/board_pdf/data/silent_board_pdf_output.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_pdf_output.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_pdf_renderer.dart';
import 'package:prifono_caa/features/boards/domain/board_repository.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/photos/data/photo_processor.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/photos/data/silent_photo_picker.dart';
import 'package:prifono_caa/features/photos/domain/photo_picker.dart';
import 'package:prifono_caa/features/profiles/presentation/profiles_controller.dart';
import 'package:prifono_caa/features/sentence/presentation/sentence_controller.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/speech/data/silent_speech_service.dart';
import 'package:prifono_caa/features/speech/domain/speech_service.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_provider.dart';
import 'package:prifono_caa/features/update/presentation/update_controller.dart';

/// Disponibiliza dependências para toda a árvore de widgets.
///
/// Os controllers avisam sozinhos quando mudam (ChangeNotifier), então o
/// escopo não precisa notificar: [updateShouldNotify] só reage à troca das
/// próprias dependências, e usamos getInheritedWidgetOfExactType (sem criar
/// dependência de rebuild).
class AppScope extends InheritedWidget {
  AppScope({
    required this.settings,
    required this.boards,
    required this.symbols,
    required this.symbolImages,
    required super.child,
    this.speech = const SilentSpeechService(),
    this.pdfRenderer = const AssetBoardPdfRenderer(),
    this.pdfOutput = const SilentBoardPdfOutput(),
    this.boardFiles = const SilentBoardFileIo(),
    this.photoPicker = const SilentPhotoPicker(),
    this.photoProcessor = const PhotoProcessor(),
    PhotoStore? photos,
    SentenceController? sentence,
    EditModeController? editMode,
    ProfilesController? profiles,
    UpdateController? updates,
    super.key,
  })  : profiles = profiles ??
            ProfilesController(repository: boards, settings: settings),
        photos = photos ?? _unusedPhotoStore(),
        sentence = sentence ?? SentenceController(),
        editMode = editMode ?? EditModeController(),
        updates = updates ?? UpdateController();

  /// Pasta das fotos quando ninguém passa uma: aponta para uma pasta
  /// temporária que não é criada enquanto nada for gravado. Serve aos testes
  /// que não mexem em fotos; o `main.dart` entrega a real.
  static PhotoStore _unusedPhotoStore() {
    return PhotoStore(
      root: Directory(p.join(Directory.systemTemp.path, 'privox_sem_fotos')),
    );
  }

  final SettingsController settings;
  final BoardRepository boards;

  /// Os perfis e qual está em uso (ADR-069). Criado aqui se ninguém passar
  /// um; o `main.dart` entrega o seu, já carregado.
  final ProfilesController profiles;

  final SymbolProvider symbols;
  final SymbolImageStore symbolImages;

  /// Voz do app. O padrão é silencioso (testes não precisam passar nada);
  /// o `main.dart` entrega a voz real (ADR-033).
  final SpeechService speech;

  /// Quem desenha o PDF das pranchas (E8-2, ADR-053).
  final BoardPdfRenderer pdfRenderer;

  /// Para onde o PDF vai. O padrão não faz nada; o `main.dart` entrega a
  /// impressão e o compartilhamento do sistema.
  final BoardPdfOutput pdfOutput;

  /// Janelas de salvar e abrir arquivo de pranchas (E8-3, ADR-054). O padrão
  /// não abre nada; o `main.dart` entrega as do sistema.
  final BoardFileIo boardFiles;

  /// Fotos próprias dos cards (ADR-061): onde ficam no aparelho.
  final PhotoStore photos;

  /// Câmera e galeria (ADR-064). O padrão não abre nada; o `main.dart`
  /// entrega o do sistema.
  final PhotoPicker photoPicker;

  /// Reduz e regrava a imagem escolhida. Os testes trocam por um falso.
  final PhotoProcessor photoProcessor;

  /// Frase em montagem (E5-2). Vive aqui para sobreviver à navegação entre
  /// pranchas. Se ninguém passar uma, o escopo cria a sua: o `AppScope` é
  /// criado uma vez só no `main.dart` e nunca reconstruído, então a frase
  /// não se perde.
  final SentenceController sentence;

  /// Modo de uso ou de edição (E5-3). O app sempre abre em uso. Criado aqui
  /// se ninguém passar um, pelo mesmo motivo da [sentence].
  final EditModeController editMode;

  /// Aviso de versão nova (ADR-073). O padrão nunca avisa; o `main.dart`
  /// entrega o do Google Play no Android.
  final UpdateController updates;

  static AppScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado acima na árvore de widgets.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return settings != oldWidget.settings ||
        boards != oldWidget.boards ||
        symbols != oldWidget.symbols ||
        symbolImages != oldWidget.symbolImages ||
        speech != oldWidget.speech ||
        pdfRenderer != oldWidget.pdfRenderer ||
        pdfOutput != oldWidget.pdfOutput ||
        boardFiles != oldWidget.boardFiles ||
        photos != oldWidget.photos ||
        photoPicker != oldWidget.photoPicker ||
        photoProcessor != oldWidget.photoProcessor ||
        sentence != oldWidget.sentence ||
        editMode != oldWidget.editMode ||
        profiles != oldWidget.profiles ||
        updates != oldWidget.updates;
  }
}