import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Câmera e galeria (E9-2, ADR-064). A câmera é a do sistema, aberta por
// intent: o Android NÃO pode ter a permissão CAMERA (declarada e não
// concedida, ela faz a captura falhar), e o iOS exige os dois textos de uso.
// Rodam da raiz.

/// O arquivo sem os comentários, para eles não contarem como configuração.
String _readXml(String path) {
  return File(path)
      .readAsStringSync()
      .replaceAll(RegExp('<!--.*?-->', dotAll: true), '');
}

/// Texto da chave [key] no Info.plist (a `<string>` logo depois dela).
String? _plistString(String plist, String key) {
  final match = RegExp('<key>$key</key>\\s*<string>(.*?)</string>', dotAll: true)
      .firstMatch(plist);
  return match?.group(1)?.trim();
}

void main() {
  group('Android', () {
    final manifest = _readXml('android/app/src/main/AndroidManifest.xml');

    test('não declara a permissão CAMERA', () {
      expect(manifest, isNot(contains('android.permission.CAMERA')));
    });

    test('enxerga o app de câmera do sistema (Android 11+)', () {
      expect(manifest, contains('android.media.action.IMAGE_CAPTURE'));
      expect(
        manifest.indexOf('android.media.action.IMAGE_CAPTURE'),
        greaterThan(manifest.indexOf('<queries>')),
      );
      expect(
        manifest.indexOf('android.media.action.IMAGE_CAPTURE'),
        lessThan(manifest.indexOf('</queries>')),
      );
    });
  });

  group('iOS', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    test('explica o uso da câmera', () {
      expect(_plistString(plist, 'NSCameraUsageDescription'), isNotEmpty);
    });

    test('explica o uso das fotos', () {
      expect(_plistString(plist, 'NSPhotoLibraryUsageDescription'), isNotEmpty);
    });
  });
}
