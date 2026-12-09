import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/photos/domain/photo_name.dart';

void main() {
  late PhotoStore store;

  setUp(() {
    final temp = Directory.systemTemp.createTempSync('privox_fotos_ler_');
    addTearDown(() => temp.deleteSync(recursive: true));
    store = PhotoStore(root: Directory(p.join(temp.path, 'photos')));
  });

  test('lê os mesmos bytes que foram gravados', () async {
    final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 9, 8, 7]);
    final name = await store.save(bytes);

    expect(await store.read(name), bytes);
  });

  test('foto que não existe: nulo, sem erro', () async {
    expect(await store.read('${'a' * 32}.jpg'), isNull);
  });

  test('nome que não é de foto é recusado', () async {
    await expectLater(store.read('../x.jpg'), throwsArgumentError);
  });

  test('PhotoName aceita só 32 dígitos hexadecimais e .jpg', () {
    expect(PhotoName.isValid('${'0f' * 16}.jpg'), isTrue);
    for (final name in [
      '',
      '${'0f' * 16}.png',
      '${'0F' * 16}.jpg',
      '${'0f' * 15}.jpg',
      '${'0f' * 17}.jpg',
      'fotos/${'0f' * 16}.jpg',
      '${'0f' * 16}.jpg\n',
      '..${'0f' * 15}.jpg',
    ]) {
      expect(PhotoName.isValid(name), isFalse, reason: name);
    }
  });
}
