import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/board_file/domain/restore_plan.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';

// ONDE CADA PERFIL DO BACKUP ENTRA (ADR-074).

const _freshDevice = [Profile(id: 1, name: '')];

RestorePlan _plan(
  List<String> incoming, {
  List<Profile> existing = _freshDevice,
  int boardsInFirst = 0,
}) {
  return planRestore(
    [for (final name in incoming) NewProfile(name: name)],
    existing: existing,
    boardsInFirst: boardsInFirst,
    defaultName: 'Perfil 1',
  );
}

List<String> _names(RestorePlan plan) =>
    [for (final profile in plan.profiles) profile.name];

void main() {
  test('aparelho novo: fica igual ao antigo', () {
    final plan = _plan(['', 'Ana', 'Bia']);

    expect(plan.into, 1);
    expect(_names(plan), ['', 'Ana', 'Bia']);
  });

  test('aparelho novo: o primeiro com nome dá o nome ao perfil vazio', () {
    final plan = _plan(['Ana']);

    expect(plan.into, 1);
    expect(_names(plan), ['Ana']);
  });

  test('com pranchas no aparelho, tudo entra como perfil novo', () {
    final plan = _plan(['', 'Ana'], boardsInFirst: 2);

    expect(plan.into, isNull);
    expect(_names(plan), ['Perfil 1 (2)', 'Ana']);
  });

  test('perfil único com nome não é aproveitado', () {
    final plan = _plan(
      ['ana'],
      existing: const [Profile(id: 7, name: 'Ana')],
    );

    expect(plan.into, isNull);
    expect(_names(plan), ['ana (2)']);
  });

  test('nomes repetidos ganham número, sem diferenciar maiúsculas', () {
    final plan = _plan(
      ['Ana', 'Ana'],
      existing: const [
        Profile(id: 1, name: 'ANA'),
        Profile(id: 2, name: 'Ana (2)'),
      ],
    );

    expect(_names(plan), ['Ana (3)', 'Ana (4)']);
  });

  test('o número cabe no tamanho máximo do nome', () {
    final long = 'a' * Profile.maxNameLength;
    final plan = _plan([long, long]);

    expect(plan.profiles.last.name, hasLength(Profile.maxNameLength));
    expect(plan.profiles.last.name, endsWith(' (2)'));
  });
}
