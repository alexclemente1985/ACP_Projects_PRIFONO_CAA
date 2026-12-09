import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:prifono_caa/features/photos/data/photo_store.dart';

void main() {
  late PhotoStore store;

  setUp(() {
    final temp = Directory.systemTemp.createTempSync('privox_fotos_apagar_');
    addTearDown(() => temp.deleteSync(recursive: true));
    store = PhotoStore(root: Directory(p.join(temp.path, 'photos')));
  });

  test('apaga a foto pedida e deixa as outras', () async {
    final first = await store.save(Uint8List.fromList([1]));
    final second = await store.save(Uint8List.fromList([2]));

    await store.delete(first);

    expect(store.fileFor(first).existsSync(), isFalse);
    expect(store.fileFor(second).existsSync(), isTrue);
  });

  test('foto que já não existe não é erro', () async {
    final name = await store.save(Uint8List.fromList([1]));
    await store.delete(name);

    await store.delete(name);
  });

  test('sem a pasta das fotos também não é erro', () async {
    await store.delete('${'0' * 32}.jpg');
  });

  test('nome que não é de foto é recusado', () async {
    await expectLater(store.delete('../x.jpg'), throwsArgumentError);
  });

  test('o aviso de muitas fotos vale a partir de 20 MB', () {
    expect(PhotoStore.backupWarningBytes, 20 * 1024 * 1024);
  });
}
