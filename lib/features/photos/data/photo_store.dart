import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:prifono_caa/features/photos/domain/photo_name.dart';

/// Guarda no aparelho as fotos próprias dos cards (ADR-061).
///
/// O card grava em `imagePath` só o NOME do arquivo, nunca o caminho inteiro:
/// a pasta do app pode mudar de lugar (outro aparelho, restauração, iOS).
class PhotoStore {
  PhotoStore({required this.root, Random? random})
      : _random = random ?? Random.secure();

  /// Pasta dentro da pasta de suporte do app. Entra na cópia de segurança do
  /// Android (`android/app/src/main/res/xml`).
  static const String folderName = 'photos';

  /// Acima deste total (20 MB), o app avisa que a cópia de segurança do
  /// Android, limitada a 25 MB por app, pode deixar de ser feita (ADR-061,
  /// ADR-064).
  static const int backupWarningBytes = 20 * 1024 * 1024;

  final Directory root;
  final Random _random;

  /// Nome gerado pelo app. Qualquer outra coisa (como um caminho vindo de um
  /// arquivo importado) é recusada.
  static bool isValidName(String name) => PhotoName.isValid(name);

  /// Onde o arquivo fica (existindo ou não).
  File fileFor(String name) {
    if (!isValidName(name)) {
      throw ArgumentError.value(name, 'name', 'nome de foto inválido');
    }
    return File(p.join(root.path, name));
  }

  /// Grava um JPEG já preparado pelo `PhotoProcessor` e devolve o nome.
  Future<String> save(Uint8List jpeg) async {
    final name = _newName();
    final file = fileFor(name);
    await root.create(recursive: true);
    // Escrita atômica, como nos pictogramas (ADR-018).
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(jpeg, flush: true);
    await temp.rename(file.path);
    return name;
  }

  /// Apaga uma foto que o editor criou e não vai usar (trocada, removida ou
  /// de um card que não foi salvo). Nome inválido é erro de programação; foto
  /// que já não existe ou que não dá para apagar agora fica por conta da
  /// arrumação na abertura seguinte do app (ADR-061).
  Future<void> delete(String name) async {
    final file = fileFor(name);
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Fica para a arrumação.
    }
  }

  /// Os bytes da foto [name], ou `null` se o arquivo não existe ou não dá
  /// para ler (o card continua sem a imagem). Nome inválido é erro de
  /// programação. Usado ao exportar o arquivo `.privox` com fotos (ADR-065).
  Future<Uint8List?> read(String name) async {
    final file = fileFor(name);
    try {
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  /// Espaço ocupado pelas fotos, em bytes.
  Future<int> totalBytes() async {
    var total = 0;
    for (final file in await _files()) {
      total += await file.length();
    }
    return total;
  }

  /// Apaga o que nenhum card usa e devolve quantos arquivos saíram.
  ///
  /// Só apaga o que foi gravado ANTES de [olderThan]: uma foto que a pessoa
  /// acabou de escolher ainda não está em nenhum card.
  Future<int> removeUnused(
    Set<String> used, {
    required DateTime olderThan,
  }) async {
    var removed = 0;
    for (final file in await _files()) {
      if (used.contains(p.basename(file.path))) continue;
      try {
        if (!(await file.lastModified()).isBefore(olderThan)) continue;
        await file.delete();
        removed++;
      } on FileSystemException {
        // Fica para a próxima abertura do app.
      }
    }
    return removed;
  }

  Future<List<File>> _files() async {
    if (!root.existsSync()) return const [];
    return [
      await for (final entity in root.list())
        if (entity is File) entity,
    ];
  }

  String _newName() {
    final digits = StringBuffer();
    for (var i = 0; i < 16; i++) {
      digits.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return '$digits.jpg';
  }
}
