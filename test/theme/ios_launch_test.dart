import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/theme/app_theme.dart';

// A abertura e o ícone do iOS (ADR-080) ficam em arquivos do Xcode, fora do
// alcance do tema do Flutter. Estes testes impedem que a cor da abertura se
// separe do tema sem ninguém ver, e que um ícone saia com transparência
// (a App Store recusa o ícone de 1024 com canal alfa). Rodam da raiz do
// projeto.

const _assets = 'ios/Runner/Assets.xcassets';
const _iconset = '$_assets/AppIcon.appiconset';

Map<String, dynamic> _json(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

String _hex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// A cor do conjunto "LaunchBackground", no claro ou no escuro.
String _launchColor({required bool dark}) {
  final colors = (_json('$_assets/LaunchBackground.colorset/Contents.json')['colors']
          as List)
      .cast<Map<String, dynamic>>();
  final entry = colors.singleWhere((item) {
    final appearances = item['appearances'] as List?;
    final isDark = appearances != null &&
        appearances.any((a) => (a as Map<String, dynamic>)['value'] == 'dark');
    return isDark == dark;
  });
  final components =
      (entry['color'] as Map<String, dynamic>)['components'] as Map<String, dynamic>;
  String channel(String key) => (components[key] as String).substring(2).toUpperCase();
  return '#${channel('red')}${channel('green')}${channel('blue')}';
}

int _uint32(List<int> bytes, int offset) {
  return (bytes[offset] << 24) |
      (bytes[offset + 1] << 16) |
      (bytes[offset + 2] << 8) |
      bytes[offset + 3];
}

void main() {
  test('no claro, a abertura do iOS tem o fundo do tema claro', () {
    expect(
      _launchColor(dark: false),
      _hex(AppTheme.light.scaffoldBackgroundColor),
    );
  });

  test('no escuro, a abertura do iOS tem o fundo do tema escuro', () {
    expect(
      _launchColor(dark: true),
      _hex(AppTheme.dark.scaffoldBackgroundColor),
    );
  });

  test('a tela de abertura usa essa cor e não tem imagem visível', () {
    final storyboard =
        File('ios/Runner/Base.lproj/LaunchScreen.storyboard').readAsStringSync();

    expect(
      storyboard,
      contains('<color key="backgroundColor" name="LaunchBackground"/>'),
    );
    expect(storyboard, contains('<namedColor name="LaunchBackground">'));
  });

  test('todo ícone do iOS existe, tem o tamanho certo e não tem transparência',
      () {
    final images =
        (_json('$_iconset/Contents.json')['images'] as List).cast<Map<String, dynamic>>();

    expect(images, isNotEmpty);
    for (final image in images) {
      final name = image['filename'] as String;
      final side = double.parse((image['size'] as String).split('x').first);
      final scale = int.parse((image['scale'] as String).substring(0, 1));
      final expected = (side * scale).round();
      final bytes = File('$_iconset/$name').readAsBytesSync();

      expect(bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47], reason: name);
      expect(_uint32(bytes, 16), expected, reason: 'largura de $name');
      expect(_uint32(bytes, 20), expected, reason: 'altura de $name');
      // Byte 25 do IHDR: tipo de cor. 2 = RGB (sem canal alfa).
      expect(bytes[25], 2, reason: '$name não pode ter canal alfa');
    }
  });
}
