import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// ADR-082: o FAB padrão tem um Hero com tag fixa. Se dois FABs coexistirem na
/// mesma tela (a troca animada do Scaffold deixa o que sai e o que entra), a
/// volta de tela lança "multiple heroes that share the same tag". Por isso todo
/// FloatingActionButton do app declara `heroTag: null`.
void main() {
  test('todo FloatingActionButton em lib/ declara heroTag: null', () {
    final pattern = RegExp(r'FloatingActionButton(\.\w+)?\(');
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      for (final match in pattern.allMatches(text)) {
        final end =
            match.end + 400 > text.length ? text.length : match.end + 400;
        if (!text.substring(match.end, end).contains('heroTag: null')) {
          offenders.add(entity.path);
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'FloatingActionButton sem heroTag: null (ADR-082)',
    );
  });
}
