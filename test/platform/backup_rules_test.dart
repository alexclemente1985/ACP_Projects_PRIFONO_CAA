import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';

// As regras da cópia de segurança do Android (ADR-061) são XML. Estes testes
// impedem que elas se separem das pastas que o app usa. Rodam da raiz.

const _main = 'android/app/src/main';

/// O arquivo sem os comentários, para eles não contarem como regra.
String _read(String path) {
  return File('$_main/$path')
      .readAsStringSync()
      .replaceAll(RegExp('<!--.*?-->', dotAll: true), '');
}

void main() {
  const rules = [
    'res/xml/backup_rules.xml',
    'res/xml/data_extraction_rules.xml',
  ];

  test('o manifesto aponta para as duas regras', () {
    final manifest = _read('AndroidManifest.xml');

    expect(
      manifest,
      contains('android:fullBackupContent="@xml/backup_rules"'),
    );
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
  });

  test('os pictogramas ficam fora da cópia na nuvem', () {
    const exclude =
        '<exclude domain="file" path="${SymbolImageStore.folderName}" />';
    for (final path in rules) {
      expect(_read(path), contains(exclude), reason: path);
    }
  });

  test('as fotos e o banco entram na cópia', () {
    for (final path in rules) {
      final xml = _read(path);

      // Um "include" faria entrar SÓ o que ele cita.
      expect(xml, isNot(contains('<include')), reason: path);
      expect(xml, isNot(contains(PhotoStore.folderName)), reason: path);
      expect(xml, isNot(contains('domain="database"')), reason: path);
    }
  });

  test('a transferência entre aparelhos leva tudo', () {
    expect(
      _read('res/xml/data_extraction_rules.xml'),
      isNot(contains('<device-transfer')),
    );
  });
}
