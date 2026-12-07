import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:prifono_caa/features/photos/data/photo_store.dart';

final Uint8List _bytes = Uint8List.fromList([1, 2, 3, 4, 5]);

void main() {
  late Directory root;
  late PhotoStore store;

  setUp(() {
    final temp = Directory.systemTemp.createTempSync('privox_fotos_');
    addTearDown(() => temp.deleteSync(recursive: true));
    // A pasta das fotos ainda não existe: é o caso da primeira vez.
    root = Directory(p.join(temp.path, PhotoStore.folderName));
    store = PhotoStore(root: root);
  });

  test('guarda a foto com um nome próprio e devolve os mesmos bytes', () async {
    final name = await store.save(_bytes);

    expect(PhotoStore.isValidName(name), isTrue);
    expect(store.fileFor(name).readAsBytesSync(), _bytes);
  });

  test('cada foto ganha um nome diferente', () async {
    final first = await store.save(_bytes);
    final second = await store.save(_bytes);

    expect(first, isNot(second));
  });

  test('recusa nomes que não são de foto', () {
    for (final name in ['', 'a.jpg', '../x.jpg', '/etc/passwd']) {
      expect(() => store.fileFor(name), throwsArgumentError, reason: name);
    }
  });

  test('soma o tamanho das fotos; sem pasta é zero', () async {
    expect(await store.totalBytes(), 0);

    await store.save(_bytes);
    await store.save(_bytes);

    expect(await store.totalBytes(), 10);
  });

  test('apaga só o que nenhum card usa, inclusive sobras', () async {
    final used = await store.save(_bytes);
    final unused = await store.save(_bytes);
    final leftover = File(p.join(root.path, 'sobra.jpg.tmp'))
      ..writeAsBytesSync(_bytes);
    for (final file in [store.fileFor(used), store.fileFor(unused), leftover]) {
      file.setLastModifiedSync(DateTime(2020));
    }

    final removed = await store.removeUnused(
      {used},
      olderThan: DateTime(2021),
    );

    expect(removed, 2);
    expect(store.fileFor(used).existsSync(), isTrue);
    expect(store.fileFor(unused).existsSync(), isFalse);
    expect(leftover.existsSync(), isFalse);
  });

  test('não apaga arquivo recente, mesmo sem uso', () async {
    final name = await store.save(_bytes);

    final removed = await store.removeUnused({}, olderThan: DateTime(2021));

    expect(removed, 0);
    expect(store.fileFor(name).existsSync(), isTrue);
  });
}
