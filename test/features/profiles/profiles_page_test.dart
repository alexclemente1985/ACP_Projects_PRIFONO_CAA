import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/presentation/boards_list_page.dart';
import 'package:prifono_caa/features/profiles/presentation/profiles_controller.dart';
import 'package:prifono_caa/features/sentence/domain/sentence_item.dart';

import '../../support/pump_editing_app.dart';
import '../../support/unlock_edit_mode.dart';

// PERFIS NA TELA DE PRANCHAS (E12-2, ADR-069).

/// Textos em português, lidos do próprio ARB.
AppLocalizations get _pt => lookupAppLocalizations(const Locale('pt'));

AppScope _scope(WidgetTester tester) =>
    AppScope.of(tester.element(find.byType(BoardsListPage)));

ProfilesController _profiles(WidgetTester tester) => _scope(tester).profiles;

/// O botão do título, que só existe no modo de edição.
Finder _titleButton(String text) => find.widgetWithText(TextButton, text);

Future<void> _openDialog(
  WidgetTester tester, {
  String title = 'Pranchas',
}) async {
  await tester.tap(_titleButton(title));
  await tester.pumpAndSettle();
  expect(find.text(_pt.profilesTitle), findsOneWidget);
}

Future<void> _closeDialog(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(TextButton, _pt.commonClose));
  await tester.pumpAndSettle();
}

/// Cria o perfil [name] pela janela (que precisa estar aberta).
Future<void> _createProfile(WidgetTester tester, String name) async {
  await tester.tap(find.widgetWithText(OutlinedButton, _pt.profileNew));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField), name);
  await tester.tap(find.widgetWithText(FilledButton, _pt.commonSave));
  await tester.pumpAndSettle();
}

/// Cria o perfil [name] e o deixa em uso, sem passar pela janela. A lista de
/// pranchas não é recarregada (só o título muda): quem precisa dela abre a
/// janela de perfis e troca por ali.
Future<void> _seedSecondProfile(WidgetTester tester, String name) async {
  final profiles = _profiles(tester);
  await profiles.create(name);
  await tester.pumpAndSettle();
}

void main() {
  group('título', () {
    testWidgets('com um perfil só, o título é o de sempre e sem botão', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});

      expect(find.text(_pt.boardsTitle), findsOneWidget);
      expect(_titleButton(_pt.boardsTitle), findsNothing);
    });

    testWidgets('em edição, o título vira o botão dos perfis', (tester) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});

      await unlockEditMode(tester);

      expect(_titleButton(_pt.boardsTitle), findsOneWidget);
    });

    testWidgets('com 2 perfis, o título leva o nome do perfil em uso', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await _seedSecondProfile(tester, 'Ana');

      expect(find.text(_pt.boardsTitleWithProfile('Ana')), findsOneWidget);
      // Em uso não há botão: trocar de perfil é só na edição.
      expect(_titleButton(_pt.boardsTitleWithProfile('Ana')), findsNothing);
    });
  });

  group('janela de perfis', () {
    testWidgets('mostra o perfil sem nome com o nome padrão, em uso', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);

      await _openDialog(tester);

      expect(find.text(_pt.profileDefaultName), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      // Só um perfil: não dá para excluir, e a janela explica por quê.
      expect(find.text(_pt.profileDeleteLast), findsOneWidget);
      final delete = tester.widget<TextButton>(
        find.widgetWithText(TextButton, _pt.profileDelete),
      );
      expect(delete.onPressed, isNull);
    });

    testWidgets('criar: nome vazio é recusado e o perfil novo passa a valer', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);
      await _openDialog(tester);

      await tester.tap(find.widgetWithText(OutlinedButton, _pt.profileNew));
      await tester.pumpAndSettle();
      expect(find.text(_pt.profileNameHelp), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, _pt.commonSave));
      await tester.pumpAndSettle();
      expect(find.text(_pt.profileNameRequired), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '  Ana  ');
      await tester.tap(find.widgetWithText(FilledButton, _pt.commonSave));
      await tester.pumpAndSettle();
      await _closeDialog(tester);

      expect(_profiles(tester).current?.name, 'Ana');
      expect(
        _titleButton(_pt.boardsTitleWithProfile('Ana')),
        findsOneWidget,
      );
      // O perfil novo começa sem pranchas.
      expect(find.text('Casa'), findsNothing);
      expect(find.text(_pt.boardsEmptyTitle), findsOneWidget);
    });

    testWidgets('trocar de perfil mostra as pranchas dele e limpa a frase', (
      tester,
    ) async {
      final app = await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);
      await _openDialog(tester);
      await _createProfile(tester, 'Ana');
      await _closeDialog(tester);
      app.sentence.add(SentenceItem.fromContent(const CardContent(label: 'Oi')));
      expect(app.sentence.isEmpty, isFalse);

      await _openDialog(tester, title: _pt.boardsTitleWithProfile('Ana'));
      await tester.tap(find.text(_pt.profileDefaultName));
      await tester.pumpAndSettle();

      // A janela fecha e a lista é a do outro perfil.
      expect(find.text(_pt.profilesTitle), findsNothing);
      expect(find.text('Casa'), findsOneWidget);
      expect(
        _titleButton(_pt.boardsTitleWithProfile(_pt.profileDefaultName)),
        findsOneWidget,
      );
      expect(
        find.text(_pt.profileInUseAnnounce(_pt.profileDefaultName)),
        findsOneWidget,
      );
      expect(app.sentence.isEmpty, isTrue);
    });

    testWidgets('tocar no perfil em uso só fecha a janela', (tester) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);
      await _openDialog(tester);

      await tester.tap(find.text(_pt.profileDefaultName));
      await tester.pumpAndSettle();

      expect(find.text(_pt.profilesTitle), findsNothing);
      expect(find.text('Casa'), findsOneWidget);
    });

    testWidgets('renomear o perfil em uso', (tester) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);
      await _openDialog(tester);

      await tester.tap(find.widgetWithText(TextButton, _pt.profileRename));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Léo');
      await tester.tap(find.widgetWithText(FilledButton, _pt.commonSave));
      await tester.pumpAndSettle();

      expect(find.text('Léo'), findsOneWidget);
      expect(_profiles(tester).current?.name, 'Léo');
    });

    testWidgets('cancelar o nome não cria nada', (tester) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);
      await _openDialog(tester);

      await tester.tap(find.widgetWithText(OutlinedButton, _pt.profileNew));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, _pt.commonCancel));
      await tester.pumpAndSettle();

      expect(_profiles(tester).profiles, hasLength(1));
    });
  });

  group('excluir perfil', () {
    testWidgets('confirma com a contagem, apaga e volta ao outro perfil', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await _seedSecondProfile(tester, 'Ana');
      final boards = _scope(tester).boards;
      await boards.createBoard(name: 'Escola');
      await unlockEditMode(tester);
      await _openDialog(
        tester,
        title: _pt.boardsTitleWithProfile('Ana'),
      );

      await tester.tap(find.widgetWithText(TextButton, _pt.profileDelete));
      await tester.pumpAndSettle();

      expect(find.text(_pt.profileDeleteTitle), findsOneWidget);
      expect(find.text(_pt.profileDeleteMessage('Ana', 1)), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, _pt.boardDelete));
      await tester.pumpAndSettle();

      // Sobrou um perfil: a janela segue aberta, sem a opção de excluir.
      expect(find.text(_pt.profileDeleteLast), findsOneWidget);
      expect(_profiles(tester).profiles, hasLength(1));
      expect(boards.currentProfileId, 1);
      await _closeDialog(tester);
      expect(find.text('Casa'), findsOneWidget);
      expect(find.text('Escola'), findsNothing);
      expect(find.text(_pt.boardsTitle), findsOneWidget);
    });

    testWidgets('cancelar a exclusão mantém o perfil', (tester) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await _seedSecondProfile(tester, 'Ana');
      await unlockEditMode(tester);
      await _openDialog(tester, title: _pt.boardsTitleWithProfile('Ana'));

      await tester.tap(find.widgetWithText(TextButton, _pt.profileDelete));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, _pt.commonCancel));
      await tester.pumpAndSettle();

      expect(_profiles(tester).profiles, hasLength(2));
      expect(find.text(_pt.profilesTitle), findsOneWidget);
    });
  });

  group('arquivo de pranchas', () {
    testWidgets('com um perfil só, o texto de sempre', (tester) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);

      await tester.tap(find.byTooltip(_pt.boardFilesSectionTitle));
      await tester.pumpAndSettle();

      expect(find.text(_pt.boardFilesExportAll), findsOneWidget);
    });

    testWidgets('com 2 perfis, diz de qual perfil são as pranchas', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await _seedSecondProfile(tester, 'Ana');
      await unlockEditMode(tester);

      await tester.tap(find.byTooltip(_pt.boardFilesSectionTitle));
      await tester.pumpAndSettle();

      expect(
        find.text(_pt.boardFilesExportAllProfile('Ana')),
        findsOneWidget,
      );
      expect(find.text(_pt.boardFilesExportAll), findsNothing);
    });
  });

  testWidgets('a edição travando fecha a janela de perfis', (tester) async {
    final app = await pumpEditingApp(tester, boards: {'Casa': const []});
    await unlockEditMode(tester);
    await _openDialog(tester);

    app.editMode.lock();
    await tester.pumpAndSettle();

    expect(find.text(_pt.profilesTitle), findsNothing);
    expect(_titleButton(_pt.boardsTitle), findsNothing);
  });
}
