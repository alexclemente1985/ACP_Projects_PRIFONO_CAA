import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/boards/presentation/board_page.dart';
import 'package:prifono_caa/features/boards/presentation/boards_list_page.dart';
import 'package:prifono_caa/features/update/domain/app_updater.dart';
import 'package:prifono_caa/features/update/presentation/update_controller.dart';
import 'package:prifono_caa/features/update/presentation/update_indicator.dart';

import '../../support/pump_editing_app.dart';
import 'fake_app_updater.dart';

const _available = 'Há uma versão nova do Privox.';
const _ready = 'Atualização baixada. Reinicie o Privox para concluir.';
const _indicator =
    'Há uma versão nova do Privox. Atualize no modo de edição.';

/// O ícone desenhado pelo cabeçalho (a faixa usa o mesmo desenho, mas não é
/// um `UpdateIndicator`).
final _indicatorIcon = find.descendant(
  of: find.byType(UpdateIndicator),
  matching: find.byType(Icon),
);

Future<EditingApp> _pump(WidgetTester tester, FakeAppUpdater updater) {
  return pumpEditingApp(
    tester,
    boards: {'Casa': []},
    updates: UpdateController(updater: updater),
  );
}

/// Simula sair para outra tela do aparelho e voltar.
Future<void> _leaveAndReturn(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
}

Future<void> _enterEdit(WidgetTester tester, EditingApp app) async {
  app.editMode.enter();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('em uso aparece só o ícone: sem faixa e sem botão', (
    tester,
  ) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);

    await _pump(tester, updater);

    expect(updater.checks, 1);
    expect(_indicatorIcon, findsOneWidget);
    expect(find.text(_available), findsNothing);
    expect(find.text('Atualizar'), findsNothing);
  });

  testWidgets('sem versão nova não há ícone', (tester) async {
    await _pump(tester, FakeAppUpdater());

    expect(_indicatorIcon, findsNothing);
  });

  testWidgets('tocar no ícone só explica: não baixa nem instala', (
    tester,
  ) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final app = await _pump(tester, updater);

    await tester.tap(_indicatorIcon);
    await tester.pumpAndSettle();

    expect(find.text(_indicator), findsOneWidget);
    expect(app.editMode.isEditing, isFalse);
    expect(updater.downloads, 0);
    expect(updater.installs, 0);

    // Deixa o balão sumir antes do fim do teste.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('o ícone também aparece dentro da prancha', (tester) async {
    await _pump(tester, FakeAppUpdater(status: UpdateStatus.available));

    await tester.tap(find.text('Casa'));
    await tester.pumpAndSettle();

    expect(find.byType(BoardPage), findsOneWidget);
    expect(_indicatorIcon, findsOneWidget);
  });

  testWidgets('voltar ao app consulta a loja de novo', (tester) async {
    final updater = FakeAppUpdater();
    await _pump(tester, updater);
    expect(_indicatorIcon, findsNothing);

    updater.status = UpdateStatus.available;
    await _leaveAndReturn(tester);

    expect(updater.checks, 2);
    expect(_indicatorIcon, findsOneWidget);
  });

  testWidgets('voltar ao app durante o download não desfaz o "Baixando"', (
    tester,
  ) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final app = await _pump(tester, updater);
    await _enterEdit(tester, app);
    await tester.tap(find.text('Atualizar'));
    await tester.pumpAndSettle();
    final checks = updater.checks;

    await _leaveAndReturn(tester);

    expect(updater.checks, checks);
    expect(find.text(_available), findsNothing);
    updater.finishDownload(UpdateDownload.downloaded);
    await tester.pumpAndSettle();
    expect(find.text(_ready), findsOneWidget);
  });

  testWidgets('na edição a faixa substitui o ícone; travar inverte', (
    tester,
  ) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final app = await _pump(tester, updater);

    await _enterEdit(tester, app);
    expect(find.text(_available), findsOneWidget);
    expect(_indicatorIcon, findsNothing);
    expect(find.byType(BoardsListPage), findsOneWidget);
    expect(find.text('Casa'), findsOneWidget);

    app.editMode.lock();
    await tester.pumpAndSettle();
    expect(find.text(_available), findsNothing);
    expect(_indicatorIcon, findsOneWidget);
  });

  testWidgets('atualizar, esperar o download e reiniciar', (tester) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final app = await _pump(tester, updater);
    await _enterEdit(tester, app);

    await tester.tap(find.text('Atualizar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Baixando a atualização. Você pode continuar usando o app.'),
      findsOneWidget,
    );

    updater.finishDownload(UpdateDownload.downloaded);
    await tester.pumpAndSettle();
    expect(find.text(_ready), findsOneWidget);

    await tester.tap(find.text('Reiniciar'));
    await tester.pumpAndSettle();
    expect(updater.installs, 1);
  });

  testWidgets('"Agora não" vale até fechar o app', (tester) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final app = await _pump(tester, updater);
    await _enterEdit(tester, app);

    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    final checks = updater.checks;
    app.editMode.lock();
    await tester.pumpAndSettle();
    // Dispensar esconde a faixa, não o sinal no modo de uso.
    expect(_indicatorIcon, findsOneWidget);
    await _enterEdit(tester, app);

    expect(find.text(_available), findsNothing);
    expect(updater.checks, checks);
  });

  testWidgets('cabeçalho em uso: texto em 200% em tela estreita', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pump(tester, FakeAppUpdater(status: UpdateStatus.available));

    expect(_indicatorIcon, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('texto em 200% numa tela baixa não estoura', (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final app = await _pump(tester, updater);

    await _enterEdit(tester, app);

    expect(find.text(_available), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
