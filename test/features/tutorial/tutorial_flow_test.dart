import 'dart:io';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/about/privox_mark.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/presentation/board_page.dart';
import 'package:prifono_caa/features/boards/presentation/boards_list_page.dart';
import 'package:prifono_caa/features/settings/data/in_memory_settings_repository.dart';
import 'package:prifono_caa/features/settings/presentation/settings_page.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/tutorial/presentation/tutorial_page.dart';
import 'package:prifono_caa/features/tutorial/presentation/tutorial_steps.dart';

import '../../support/pump_editing_app.dart';
import '../../support/unlock_edit_mode.dart';

// TUTORIAL EM CARROSSEL E BOTÃO "?" (E12-3, ADR-069).

/// Textos em português, lidos do próprio ARB.
AppLocalizations get _pt => lookupAppLocalizations(const Locale('pt'));

const int _steps = 6;

/// Como aparece na tela (em maiúsculas); o leitor de tela recebe o normal.
String _stepOf(int current) =>
    _pt.tutorialStepOf(current, _steps).toUpperCase();

List<String> get _titles => [
  _pt.tutorialStep1Title,
  _pt.tutorialStep2Title,
  _pt.tutorialStep3Title,
  _pt.tutorialStep4Title,
  _pt.tutorialStep5Title,
  _pt.tutorialStep6Title,
];

/// Os títulos dos cartões de cada passo.
List<List<String>> get _cards => [
  [_pt.tutorialStep1Item1Title, _pt.tutorialStep1Item2Title],
  [
    _pt.tutorialStep2Item1Title,
    _pt.tutorialStep2Item2Title,
    _pt.tutorialStep2Item3Title,
  ],
  [
    _pt.tutorialStep3Item1Title,
    _pt.tutorialStep3Item2Title,
    _pt.tutorialStep3Item3Title,
  ],
  [
    _pt.tutorialStep4Item1Title,
    _pt.tutorialStep4Item2Title,
    _pt.tutorialStep4Item3Title,
  ],
  [
    _pt.tutorialStep5Item1Title,
    _pt.tutorialStep5Item2Title,
    _pt.tutorialStep5Item3Title,
  ],
  [
    _pt.tutorialStep6Item1Title,
    _pt.tutorialStep6Item2Title,
    _pt.tutorialStep6Item3Title,
    _pt.tutorialStep6Item4Title,
  ],
];

/// O app inteiro, com a splash, com o tutorial de primeira abertura ligado
/// (como no `main.dart`) e uma prancha, "Casa".
Future<SettingsController> _pumpFirstRun(
  WidgetTester tester, {
  SettingsController? settings,
}) async {
  final provider = ArasaacProvider(
    client: MockClient((_) async => http.Response('[]', 404)),
  );
  final root = Directory.systemTemp.createTempSync('privox_tutorial_');
  addTearDown(() => root.deleteSync(recursive: true));
  final repository = InMemoryBoardRepository();
  await repository.createBoard(name: 'Casa');
  final used = settings ?? SettingsController(showTutorialOnFirstRun: true);

  await tester.pumpWidget(
    AppScope(
      settings: used,
      boards: repository,
      symbols: provider,
      symbolImages: SymbolImageStore(root: root, provider: provider),
      child: const PrifonoApp(),
    ),
  );
  await tester.pumpAndSettle();
  return used;
}

/// Sai das boas-vindas para o passo 1.
Future<void> _start(WidgetTester tester) async {
  await tester.tap(
    find.widgetWithText(FilledButton, _pt.tutorialWelcomeButton),
  );
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, _pt.tutorialNext));
  await tester.pumpAndSettle();
}

Future<void> _openHelp(WidgetTester tester) async {
  await tester.tap(find.byTooltip(_pt.tutorialHelpTooltip));
  await tester.pumpAndSettle();
}

void _reduceMotionOn(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  group('primeira abertura', () {
    testWidgets('depois da splash vêm as boas-vindas', (tester) async {
      await _pumpFirstRun(tester);

      expect(find.byType(TutorialPage), findsOneWidget);
      expect(find.byType(BoardsListPage), findsNothing);
      expect(find.text(_pt.tutorialWelcomeTitle), findsOneWidget);
      expect(find.text(_stepOf(1)), findsNothing);
    });

    testWidgets('boas-vindas: a marca, o convite e um botão só', (
      tester,
    ) async {
      await _pumpFirstRun(tester);

      expect(find.byType(PrivoxMark), findsOneWidget);
      expect(find.text(_pt.appName.toUpperCase()), findsOneWidget);
      expect(find.text(_pt.tutorialWelcomeCardTitle), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);

      await _start(tester);

      expect(find.text(_stepOf(1)), findsOneWidget);
      expect(find.text(_pt.tutorialStep1Title), findsOneWidget);
    });

    testWidgets('"Pular" aparece em todos os seis passos', (tester) async {
      await _pumpFirstRun(tester);
      expect(
        find.widgetWithText(TextButton, _pt.tutorialSkip),
        findsOneWidget,
      );
      await _start(tester);

      for (var step = 1; step <= _steps; step++) {
        expect(find.text(_stepOf(step)), findsOneWidget);
        expect(find.text(_titles[step - 1]), findsOneWidget);
        expect(
          find.widgetWithText(TextButton, _pt.tutorialSkip),
          findsOneWidget,
        );
        if (step < _steps) await _next(tester);
      }
    });

    testWidgets('"Pular" leva à lista de pranchas e marca como visto', (
      tester,
    ) async {
      final settings = await _pumpFirstRun(tester);

      await tester.tap(find.widgetWithText(TextButton, _pt.tutorialSkip));
      await tester.pumpAndSettle();

      expect(find.byType(TutorialPage), findsNothing);
      expect(find.byType(BoardsListPage), findsOneWidget);
      expect(find.text('Casa'), findsOneWidget);
      expect(settings.shouldShowTutorial, isFalse);
    });

    testWidgets('no último passo o botão é "Começar a usar" e leva à lista', (
      tester,
    ) async {
      final settings = await _pumpFirstRun(tester);
      expect(find.text(_pt.tutorialStart), findsNothing);
      await _start(tester);

      for (var step = 1; step < _steps; step++) {
        await _next(tester);
      }
      expect(find.text(_stepOf(_steps)), findsOneWidget);
      expect(find.text(_pt.tutorialNext), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, _pt.tutorialStart));
      await tester.pumpAndSettle();

      expect(find.byType(BoardsListPage), findsOneWidget);
      expect(settings.shouldShowTutorial, isFalse);
    });

    testWidgets('"Voltar" volta um passo e, do primeiro, às boas-vindas', (
      tester,
    ) async {
      await _pumpFirstRun(tester);
      await _start(tester);
      final previous = find.widgetWithText(OutlinedButton, _pt.tutorialPrevious);

      await _next(tester);
      expect(find.text(_stepOf(2)), findsOneWidget);
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(find.text(_stepOf(1)), findsOneWidget);

      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(find.text(_pt.tutorialWelcomeTitle), findsOneWidget);
    });

    testWidgets('arrastar de lado troca de passo', (tester) async {
      await _pumpFirstRun(tester);
      await _start(tester);

      await tester.fling(
        find.text(_pt.tutorialStep1Title),
        const Offset(-400, 0),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text(_stepOf(2)), findsOneWidget);
    });

    testWidgets('o "voltar" do sistema volta uma tela; na primeira, sai', (
      tester,
    ) async {
      await _pumpFirstRun(tester);
      await _start(tester);
      await _next(tester);
      expect(find.text(_stepOf(2)), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_stepOf(1)), findsOneWidget);
      expect(find.byType(TutorialPage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_pt.tutorialWelcomeTitle), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(BoardsListPage), findsOneWidget);
    });

    testWidgets('nada avança sozinho', (tester) async {
      await _pumpFirstRun(tester);

      await tester.pump(const Duration(minutes: 1));

      expect(find.text(_pt.tutorialWelcomeTitle), findsOneWidget);
    });

    testWidgets('na abertura seguinte vai direto para a lista', (tester) async {
      final repository = InMemorySettingsRepository();
      final first = SettingsController(
        repository: repository,
        showTutorialOnFirstRun: true,
      );
      await _pumpFirstRun(tester, settings: first);
      await tester.tap(find.widgetWithText(TextButton, _pt.tutorialSkip));
      await tester.pumpAndSettle();

      // "Fecha" o app e abre de novo, com as mesmas preferências gravadas.
      await tester.pumpWidget(const SizedBox());
      final second = SettingsController(
        repository: repository,
        showTutorialOnFirstRun: true,
      );
      await second.load();
      await _pumpFirstRun(tester, settings: second);

      expect(find.byType(TutorialPage), findsNothing);
      expect(find.byType(BoardsListPage), findsOneWidget);
    });
  });

  group('conteúdo', () {
    testWidgets('cada passo mostra o título e os seus cartões', (tester) async {
      await _pumpFirstRun(tester);
      await _start(tester);

      for (var step = 1; step <= _steps; step++) {
        for (final title in _cards[step - 1]) {
          expect(find.text(title), findsOneWidget, reason: 'passo $step');
        }
        if (step < _steps) await _next(tester);
      }
    });

    test('cita o backup geral e o aviso de atualização como no app', () {
      expect(_pt.tutorialStep5Item3Body, contains(_pt.backupMenu));
      expect(_pt.tutorialStep6Item4Body, contains('modo de edição'));
    });
  });

  group('plataforma (ADR-079)', () {
    test('sem atualizações, o passo 6 perde só o último cartão', () {
      final com = tutorialSteps(_pt);
      final sem = tutorialSteps(_pt, withUpdates: false);

      expect(sem.length, com.length);
      for (var i = 0; i < sem.length - 1; i++) {
        expect(
          sem[i].items.length,
          com[i].items.length,
          reason: 'passo ${i + 1}',
        );
      }
      expect(sem.last.items.length, com.last.items.length - 1);
      expect(
        sem.last.items.map((item) => item.title),
        isNot(contains(_pt.tutorialStep6Item4Title)),
      );
    });

    testWidgets('no iPhone o passo 6 não tem o cartão "Atualizações"', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await _pumpFirstRun(tester);
        await _start(tester);
        for (var step = 1; step < _steps; step++) {
          await _next(tester);
        }

        expect(find.text(_stepOf(_steps)), findsOneWidget);
        expect(find.text(_titles[_steps - 1]), findsOneWidget);
        for (final title in _cards[_steps - 1].take(3)) {
          expect(find.text(title), findsOneWidget);
        }
        expect(find.text(_pt.tutorialStep6Item4Title), findsNothing);
        expect(find.text(_pt.tutorialStep6Item4Body), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('botão "?"', () {
    testWidgets('na lista de pranchas, em uso, abre o tutorial com "Fechar"', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      expect(find.byTooltip(_pt.tutorialHelpTooltip), findsOneWidget);

      await _openHelp(tester);

      expect(find.byType(TutorialPage), findsOneWidget);
      expect(find.text(_pt.tutorialWelcomeTitle), findsOneWidget);
      expect(find.text(_pt.tutorialSkip), findsNothing);
      expect(find.widgetWithText(TextButton, _pt.commonClose), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, _pt.commonClose));
      await tester.pumpAndSettle();

      expect(find.byType(TutorialPage), findsNothing);
      expect(find.byType(BoardsListPage), findsOneWidget);
    });

    testWidgets('em edição, fechar volta ao mesmo lugar e a edição segue', (
      tester,
    ) async {
      final app = await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);
      expect(app.editMode.isEditing, isTrue);

      await _openHelp(tester);
      await tester.tap(find.widgetWithText(TextButton, _pt.commonClose));
      await tester.pumpAndSettle();

      expect(find.byType(BoardsListPage), findsOneWidget);
      expect(app.editMode.isEditing, isTrue);
    });

    testWidgets('na prancha, também em uso, e fechar volta para a prancha', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await tester.tap(find.text('Casa'));
      await tester.pumpAndSettle();
      expect(find.byType(BoardPage), findsOneWidget);

      await _openHelp(tester);
      await _start(tester);
      for (var step = 1; step < _steps; step++) {
        await _next(tester);
      }
      // No último passo o botão de baixo é "Começar a usar", e só fecha.
      await tester.tap(find.widgetWithText(FilledButton, _pt.tutorialStart));
      await tester.pumpAndSettle();

      expect(find.byType(TutorialPage), findsNothing);
      expect(find.byType(BoardPage), findsOneWidget);
    });

    testWidgets('o "voltar" do sistema nas boas-vindas fecha o tutorial', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await _openHelp(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(TutorialPage), findsNothing);
      expect(find.byType(BoardsListPage), findsOneWidget);
    });

    testWidgets('abrir pelo "?" não mexe no "já visto"', (tester) async {
      final app = await pumpEditingApp(tester, boards: {'Casa': const []});

      await _openHelp(tester);
      await tester.tap(find.widgetWithText(TextButton, _pt.commonClose));
      await tester.pumpAndSettle();

      expect(app.settings.shouldShowTutorial, isFalse);
    });

    testWidgets('os Ajustes têm "Ver o tutorial", e fechar volta aos Ajustes', (
      tester,
    ) async {
      await pumpEditingApp(tester, boards: {'Casa': const []});
      await tester.tap(find.byTooltip(_pt.settingsTitle));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);

      await tester.ensureVisible(find.text(_pt.tutorialSettingsButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_pt.tutorialSettingsButton));
      await tester.pumpAndSettle();
      expect(find.byType(TutorialPage), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, _pt.commonClose));
      await tester.pumpAndSettle();

      expect(find.byType(TutorialPage), findsNothing);
      expect(find.byType(SettingsPage), findsOneWidget);
    });
  });

  group('acessibilidade', () {
    testWidgets('com "reduzir movimento" o passo muda na hora', (tester) async {
      _reduceMotionOn(tester);
      await _pumpFirstRun(tester);

      await tester.tap(
        find.widgetWithText(FilledButton, _pt.tutorialWelcomeButton),
      );
      await tester.pump();

      expect(find.text(_stepOf(1)), findsOneWidget);
    });

    testWidgets('texto em 200% no celular: sem estouro e botões grandes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpFirstRun(tester);
      expect(tester.takeException(), isNull, reason: 'boas-vindas');
      await _start(tester);

      for (var step = 1; step <= _steps; step++) {
        expect(tester.takeException(), isNull, reason: 'passo $step');
        expect(find.byType(Scrollable), findsWidgets);
        final skip = find.widgetWithText(TextButton, _pt.tutorialSkip);
        expect(tester.getSize(skip).height, greaterThanOrEqualTo(48));
        final action = find.byType(FilledButton);
        expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
        if (step < _steps) await _next(tester);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('o número do passo é uma região viva para o leitor de tela', (
      tester,
    ) async {
      await _pumpFirstRun(tester);
      await _start(tester);
      final handle = tester.ensureSemantics();
      await tester.pump();

      final node = tester.getSemantics(find.text(_stepOf(1)));
      final spoken = _pt.tutorialStepOf(1, _steps);

      expect(node, isSemantics(label: spoken, isLiveRegion: true));
      handle.dispose();
    });

    testWidgets('o título de cada passo é um cabeçalho', (tester) async {
      await _pumpFirstRun(tester);
      await _start(tester);
      final handle = tester.ensureSemantics();
      await tester.pump();

      final node = tester.getSemantics(find.text(_pt.tutorialStep1Title));

      expect(
        node,
        isSemantics(label: _pt.tutorialStep1Title, isHeader: true),
      );
      handle.dispose();
    });
  });
}
