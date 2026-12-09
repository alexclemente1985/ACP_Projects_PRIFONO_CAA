import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/photos/data/photo_processor.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_provider.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// Situação da imagem do pictograma escolhido (ADR-030).
enum SymbolDownloadStatus { none, downloading, ready, failed }

/// Rascunho de um card em edição: imagem (pictograma OU foto), estado do
/// download, classe gramatical (cor) e a prancha de destino (link).
///
/// Uma imagem por card (ADR-061, decisão 4): escolher um pictograma tira a
/// foto e vice-versa.
///
/// Rótulo e texto falado ficam nos TextEditingControllers da tela; eles
/// entram em [buildContent]. Sem widgets aqui: testável sem tela.
///
/// Fotos: cada foto escolhida vira um arquivo novo na hora. O rascunho sabe
/// quais arquivos criou e apaga os que não chegaram a um card salvo (foto
/// trocada, removida ou editor fechado sem salvar), para uma foto desistida
/// não ficar no aparelho (ADR-064). A foto que o card já tinha antes nunca é
/// apagada aqui: só a arrumação da abertura do app faz isso (ADR-061).
class CardDraftController extends ChangeNotifier {
  CardDraftController({
    required this._images,
    this._initial,
    this._photos,
    this._processor = const PhotoProcessor(),
  });

  final SymbolImageStore _images;
  final CardContent? _initial;

  /// Sem a pasta das fotos o rascunho mostra a foto que o card já tem (nada),
  /// mas não aceita foto nova ([addPhoto] lança [StateError]).
  final PhotoStore? _photos;
  final PhotoProcessor _processor;

  late SymbolRef? _symbol = _initial?.symbol;
  late WordClass? _wordClass = _initial?.wordClass;

  /// Nome do arquivo da foto do card (ADR-061); `null` = sem foto.
  late String? _photo = _initial?.imagePath;

  /// Fotos criadas nesta edição (nomes de arquivo).
  final Set<String> _createdPhotos = {};
  bool _processingPhoto = false;
  bool _saved = false;

  /// Cor livre LEGADA (ADR-038): só existe em cards antigos e some assim que a
  /// pessoa mexe na classe gramatical.
  late int? _backgroundColor = _initial?.backgroundColor;
  late int? _linkBoardId = _initial?.linkBoardId;

  /// Símbolo que já vinha salvo conta como pronto: não baixamos de novo.
  late SymbolDownloadStatus _status = _symbol == null
      ? SymbolDownloadStatus.none
      : SymbolDownloadStatus.ready;

  SymbolErrorKind? _error;
  int _generation = 0;
  bool _disposed = false;

  SymbolRef? get symbol => _symbol;
  WordClass? get wordClass => _wordClass;
  int? get backgroundColor => _backgroundColor;

  /// O card tem uma foto própria (ADR-064)?
  bool get hasPhoto => _photo != null;

  /// O card tem alguma imagem, foto ou pictograma?
  bool get hasImage => _symbol != null || _photo != null;

  /// A foto está sendo preparada (reduzida e gravada).
  bool get isProcessingPhoto => _processingPhoto;

  /// Prancha que o card abre ao ser tocado em modo de uso (null = só fala).
  int? get linkBoardId => _linkBoardId;
  SymbolDownloadStatus get symbolStatus => _status;

  /// Tipo da falha do último download (null se não falhou ou se não foi de rede).
  SymbolErrorKind? get downloadError => _error;

  /// Só se salva com a imagem em mãos: baixando, preparando ou com falha, não.
  bool get canSave =>
      !_processingPhoto &&
      _status != SymbolDownloadStatus.downloading &&
      _status != SymbolDownloadStatus.failed;

  /// Arquivo local da imagem do card, foto ou pictograma (pode ainda não
  /// existir).
  File? get imageFile {
    final photo = _photo;
    if (photo != null) {
      final photos = _photos;
      if (photos == null || !PhotoStore.isValidName(photo)) return null;
      return photos.fileFor(photo);
    }
    final ref = _symbol;
    if (ref == null) return null;
    return _images.fileFor(ref, size: SymbolImageSize.medium);
  }

  /// Escolhe um símbolo e baixa a imagem. Nunca lança: falha vira `failed`.
  /// A foto do card, se houver, sai (uma imagem por card).
  Future<void> selectSymbol(SymbolRef ref) async {
    _discardPhoto();
    _symbol = ref;
    await _download(ref);
  }

  /// Tenta baixar de novo depois de uma falha.
  Future<void> retryDownload() async {
    final ref = _symbol;
    if (ref == null || _status != SymbolDownloadStatus.failed) return;
    await _download(ref);
  }

  void removeSymbol() {
    _generation++; // descarta qualquer download em andamento
    _symbol = null;
    _status = SymbolDownloadStatus.none;
    _error = null;
    notifyListeners();
  }

  /// Prepara a imagem [source] (bytes do seletor ou da câmera) como foto do
  /// card: reduz, grava e troca o pictograma ou a foto anterior. Devolve
  /// `null` se deu certo, ou o motivo da falha (nesse caso nada muda). Não
  /// lança por causa da imagem; [StateError] se o rascunho não tem pasta de
  /// fotos.
  Future<PhotoError?> addPhoto(Uint8List source) async {
    final photos = _photos;
    if (photos == null) {
      throw StateError('Este rascunho não tem pasta de fotos.');
    }
    if (_processingPhoto) return null;
    _processingPhoto = true;
    notifyListeners();
    try {
      final jpeg = await _processor.process(source);
      final String name;
      try {
        name = await photos.save(jpeg);
      } on IOException {
        throw const PhotoException(PhotoError.saveFailed);
      }
      if (_disposed) {
        // O editor fechou durante o preparo: a foto não tem para onde ir.
        unawaited(photos.delete(name));
        return null;
      }
      _createdPhotos.add(name);
      _discardPhoto();
      // Uma imagem por card: o pictograma, e o download dele, saem.
      _generation++;
      _symbol = null;
      _status = SymbolDownloadStatus.none;
      _error = null;
      _photo = name;
      return null;
    } on PhotoException catch (error) {
      return error.kind;
    } on Exception catch (_) {
      // Falha inesperada ao decodificar ou regravar: para a pessoa, é "não
      // deu para ler esta imagem".
      return PhotoError.unreadable;
    } finally {
      _processingPhoto = false;
      if (!_disposed) notifyListeners();
    }
  }

  void removePhoto() {
    if (_photo == null) return;
    _discardPhoto();
    notifyListeners();
  }

  /// O editor gravou o card com o conteúdo de [buildContent]: a foto atual
  /// agora pertence a ele e sobrevive ao [dispose].
  void markSaved() => _saved = true;

  /// Escolhe a classe gramatical (null = "Nenhuma"). Qualquer escolha também
  /// descarta a cor livre legada, para a cor do card ser a da classe (ou a do
  /// tema, em "Nenhuma").
  void setWordClass(WordClass? wordClass) {
    if (wordClass == _wordClass && _backgroundColor == null) return;
    _wordClass = wordClass;
    _backgroundColor = null;
    notifyListeners();
  }

  void setLinkBoardId(int? boardId) {
    if (boardId == _linkBoardId) return;
    _linkBoardId = boardId;
    notifyListeners();
  }

  /// Monta o conteúdo final. Lança [StateError] se ainda não pode salvar.
  CardContent buildContent({
    required String label,
    required String speechText,
  }) {
    if (!canSave) {
      throw StateError('A imagem do card ainda não está pronta para salvar.');
    }
    final speech = speechText.trim();
    return CardContent(
      label: label.trim(),
      speechText: speech.isEmpty ? null : speech,
      symbol: _symbol,
      imagePath: _photo,
      backgroundColor: _backgroundColor,
      linkBoardId: _linkBoardId,
      wordClass: _wordClass,
    );
  }

  /// Tira a foto do rascunho. Se foi criada nesta edição, apaga o arquivo.
  void _discardPhoto() {
    final old = _photo;
    _photo = null;
    if (old != null) _deleteIfCreatedHere(old);
  }

  void _deleteIfCreatedHere(String name) {
    if (!_createdPhotos.remove(name)) return;
    final photos = _photos;
    if (photos != null) unawaited(photos.delete(name));
  }

  Future<void> _download(SymbolRef ref) async {
    // Cada download ganha um número; resposta de número antigo é descartada
    // (a pessoa pode trocar de pictograma antes do primeiro terminar).
    final generation = ++_generation;
    _status = SymbolDownloadStatus.downloading;
    _error = null;
    notifyListeners();
    try {
      await _images.ensure(ref);
      if (_isStale(generation)) return;
      _status = SymbolDownloadStatus.ready;
    } on SymbolProviderException catch (error) {
      if (_isStale(generation)) return;
      _status = SymbolDownloadStatus.failed;
      _error = error.kind;
    } on Exception {
      if (_isStale(generation)) return;
      _status = SymbolDownloadStatus.failed;
      _error = null;
    }
    notifyListeners();
  }

  bool _isStale(int generation) => _disposed || generation != _generation;

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    // Salvo: a foto atual é do card e fica. Sem salvar: nenhuma foto criada
    // aqui serve para nada.
    final keep = _saved ? _photo : null;
    for (final name in _createdPhotos.toList()) {
      if (name != keep) _deleteIfCreatedHere(name);
    }
    super.dispose();
  }
}
