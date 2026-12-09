import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:prifono_caa/features/photos/data/photo_processor.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';
import 'package:prifono_caa/features/photos/domain/photo_picker.dart';
import 'package:prifono_caa/features/photos/domain/photo_source.dart';

/// Pasta de fotos que não toca no disco: os testes de tela rodam num relógio
/// falso, onde a leitura e a escrita de arquivos de verdade nunca terminam.
///
/// (Os nomes não terminam em `_test` de propósito: é só um apoio.)
class FakePhotoStore extends PhotoStore {
  FakePhotoStore() : super(root: Directory('/privox_pasta_de_fotos_falsa'));

  /// Nomes gravados e apagados, na ordem.
  final List<String> saved = [];
  final List<String> deleted = [];

  /// O que [totalBytes] responde.
  int total = 1000;

  /// Fotos "no disco", por nome: [save] grava aqui e [read] lê daqui. Os
  /// testes podem pôr fotos direto (`files[nome] = bytes`).
  final Map<String, Uint8List> files = {};

  /// Se preenchido, [save] falha quando já há tantas fotos gravadas.
  int? failSaveAfter;

  int _next = 0;

  /// Nome válido (32 dígitos hexadecimais) da foto de número [index].
  static String nameOf(int index) =>
      '${index.toRadixString(16).padLeft(32, '0')}.jpg';

  @override
  Future<String> save(Uint8List jpeg) async {
    final limit = failSaveAfter;
    if (limit != null && saved.length >= limit) {
      throw const FileSystemException('disco cheio');
    }
    final name = nameOf(_next++);
    saved.add(name);
    files[name] = jpeg;
    return name;
  }

  @override
  Future<void> delete(String name) async {
    deleted.add(name);
    files.remove(name);
  }

  @override
  Future<Uint8List?> read(String name) async => files[name];

  @override
  Future<int> totalBytes() async => total;
}

/// Seletor falso: devolve [result] (ou lança [error]) quando [gate] termina.
class FakePhotoPicker implements PhotoPicker {
  Uint8List? result = Uint8List.fromList([1, 2, 3]);
  PhotoException? error;

  /// Se preenchido, o seletor "fica aberto" até este Completer terminar.
  Completer<void>? gate;

  /// Cada chamada, na ordem.
  final List<PhotoSource> calls = [];

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    calls.add(source);
    await gate?.future;
    final failure = error;
    if (failure != null) throw failure;
    return result;
  }
}

/// Processador falso: devolve [output] sem decodificar nada.
class FakePhotoProcessor implements PhotoProcessor {
  Uint8List output = Uint8List.fromList([9, 9, 9]);
  PhotoError? failure;

  /// Quantas imagens chegaram.
  int calls = 0;

  @override
  Future<Uint8List> process(Uint8List source) async {
    calls++;
    final error = failure;
    if (error != null) throw PhotoException(error);
    return output;
  }
}
