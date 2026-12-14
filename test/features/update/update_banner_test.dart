import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/boards/presentation/boards_list_page.dart';
import 'package:prifono_caa/features/update/domain/app_updater.dart';
import 'package:prifono_caa/features/update/presentation/update_controller.dart';

import '../../support/pump_editing_app.dart';
import 'fake_app_updater.dart';

const _available = 'Há uma versão nova do Privox.';
const _ready = 'Atualização baixada. Reinicie o Privox para concluir.';

Future<EditingApp> _pump(WidgetTester tester, FakeAppUpdater updater) {
  return pumpEditingApp(
    tester,
    boards: {'Casa': []},
    updates: UpdateController(updater: updater),
  );
}

Future<void> _enterEdit(WidgetTester tester, EditingApp app) async {
  app.editMode.enter();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('em uso a loja não é consultada e nada aparece', (tester) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);

    await _pump(tester, updater);

    expect(updater.checks, 0);
    expect(find.text(_available), findsNothing);
  });

  testWidgets('entrar na edição mostra o aviso; travar esconde', (
    tester,
  ) async {
    final updater = FakeAppUpdater(status: UpdateStatus.available);
    final app = await _pump(tester, updater);

    await _enterEdit(tester, app);
    expect(find.text(_available), findsOneWidget);
    expect(find.byType(BoardsListPage), findsOneWidget);
    expect(find.text('Casa'), findsOneWidget);

    app.editMode.lock();
    await tester.pumpAndSettle();
    expect(find.text(_available), findsNothing);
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
    app.editMode.lock();
    await tester.pumpAndSettle();
    await _enterEdit(tester, app);

    expect(find.text(_available), findsNothing);
    expect(updater.checks, 1);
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
