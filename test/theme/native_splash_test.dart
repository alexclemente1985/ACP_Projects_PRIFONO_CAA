import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/theme/app_theme.dart';

// A abertura nativa do Android (ADR-055) é XML, fora do alcance do tema do
// Flutter. Estes testes impedem que as duas cores se separem sem ninguém ver.
// Rodam da raiz do projeto.

const _res = 'android/app/src/main/res';

String _read(String path) => File('$_res/$path').readAsStringSync();

String _hex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

String _splashColor(String folder) {
  final match = RegExp('<color name="splash_background">([^<]+)</color>')
      .firstMatch(_read('$folder/colors.xml'));
  return match!.group(1)!;
}

/// O conteúdo do estilo [name] em `<folder>/styles.xml`.
String _style(String folder, String name) {
  final match = RegExp('<style name="$name".*?</style>', dotAll: true)
      .firstMatch(_read('$folder/styles.xml'));
  return match!.group(0)!;
}

String _item(String name, String value) => '<item name="$name">$value</item>';

void main() {
  test('no claro, a cor da abertura é o fundo do tema claro', () {
    expect(
      _splashColor('values'),
      _hex(AppTheme.light.scaffoldBackgroundColor),
    );
  });

  test('no escuro, a cor da abertura é o fundo do tema escuro', () {
    expect(
      _splashColor('values-night'),
      _hex(AppTheme.dark.scaffoldBackgroundColor),
    );
  });

  test('antes do Android 12, a tela de abertura usa essa cor', () {
    for (final folder in ['drawable', 'drawable-v21']) {
      final xml = _read('$folder/launch_background.xml');

      expect(xml, contains('android:drawable="@color/splash_background"'));
    }
  });

  test('a janela por trás do Flutter usa essa cor', () {
    for (final folder in ['values', 'values-night']) {
      expect(
        _style(folder, 'NormalTheme'),
        contains(_item('android:windowBackground', '@color/splash_background')),
        reason: folder,
      );
    }
  });

  test('no Android 12+, claro e escuro: só a cor, sem ícone', () {
    for (final folder in ['values-v31', 'values-night-v31']) {
      final launch = _style(folder, 'LaunchTheme');

      expect(
        launch,
        contains(
          _item(
            'android:windowSplashScreenBackground',
            '@color/splash_background',
          ),
        ),
        reason: folder,
      );
      expect(
        launch,
        contains(
          _item(
            'android:windowSplashScreenAnimatedIcon',
            '@android:color/transparent',
          ),
        ),
        reason: folder,
      );
    }
  });
}
