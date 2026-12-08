import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/sentence/domain/sentence_bar_layout.dart';
import 'package:prifono_caa/features/sentence/domain/sentence_item.dart';
import 'package:prifono_caa/features/sentence/presentation/sentence_bar.dart';
import 'package:prifono_caa/features/sentence/presentation/sentence_controller.dart';
import 'package:prifono_caa/features/settings/data/in_memory_settings_repository.dart';
import 'package:prifono_caa/features/settings/presentation/settings_page.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

const _phone = Size(390, 844);
const _tablet = Size(800, 1280);
const _hint = 'Toque nos cards para montar uma frase.';
const _switchTitle = 'Usar a largura toda da tela';

const _water = SentenceItem(
  label: 'Água',
  speech: 'Água',
  symbol: SymbolRef(source: SymbolRef.arasaac, id: '2349'),
);

void _setScreen(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Widget _scope(
  SettingsController settings,
  InMemoryBoardRepository boards,
  SentenceController sentence,
  Widget child,
) {
  final provider = ArasaacProvider(
    client: MockClient((_) async => http.Response('[]', 404)),
  );
  final root = Directory.systemTemp.createTempSync('privox_layout_');
  addTearDown(() => root.deleteSync(recursive: true));
  return AppScope(
    settings: settings,
    boards: boards,
    symbols: provider,
    symbolImages: SymbolImageStore(root: root, provider: provider),
    sentence: sentence,
    child: child,
  );
}

/// Sobe o app e abre a prancha "Casa".
Future<SentenceController> _openBoard(
  WidgetTester tester, {
  bool fullWidth = true,
}) async {
  final settings = SettingsController();
  await settings.setSentenceBarFullWidth(fullWidth);
  final boards = InMemoryBoardRepository();
  await boards.createBoard(name: 'Casa');
  final sentence = SentenceController();
  await tester.pumpWidget(
    _scope(settings, boards, sentence, const PrifonoApp()),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Casa'));
  await tester.pumpAndSettle();
  return sentence;
}

Future<SettingsController> _openSettings(WidgetTester tester) async {
  final settings = SettingsController();
  await tester.pumpWidget(
    _scope(
      settings,
      InMemoryBoardRepository(),
      SentenceController(),
      const MaterialApp(
        locale: Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return settings;
}

Rect _speakButton(WidgetTester tester) {
  return tester.getRect(find.widgetWithIcon(IconButton, Icons.volume_up));
}

Finder _inBar(Finder matching) {
  return find.descendant(of: find.byType(SentenceBar), matching: matching);
}

void main() {
  group('quando empilhar (ADR-062)', () {
    test('só em tela estreita e com altura suficiente', () {
      expect(SentenceBarLayout.fitsStacked(_phone), isTrue);
      expect(SentenceBarLayout.fitsStacked(const Size(844, 390)), isFalse);
      expect(SentenceBarLayout.fitsStacked(const Size(600, 960)), isFalse);
      expect(SentenceBarLayout.fitsStacked(const Size(390, 400)), isFalse);
    });

    test('celular é celular em pé ou deitado', () {
      expect(SentenceBarLayout.isPhone(_phone), isTrue);
      expect(SentenceBarLayout.isPhone(const Size(844, 390)), isTrue);
      expect(SentenceBarLayout.isPhone(_tablet), isFalse);
    });
  });

  group('preferência gravada', () {
    test('vem ligada e desligar grava', () async {
      final repository = InMemorySettingsRepository();
      final settings = SettingsController(repository: repository);
      expect(settings.sentenceBarFullWidth, isTrue);

      await settings.setSentenceBarFullWidth(false);

      expect(
        await repository.read(SettingsController.sentenceBarFullWidthKey),
        'false',
      );
    });

    test('carrega o que foi gravado; valor estranho vale ligado', () async {
      final repository = InMemorySettingsRepository();
      final settings = SettingsController(repository: repository);

      await repository.write(
        SettingsController.sentenceBarFullWidthKey,
        'false',
      );
      await settings.load();
      expect(settings.sentenceBarFullWidth, isFalse);

      await repository.write(SettingsController.sentenceBarFullWidthKey, 'x');
      await settings.load();
      expect(settings.sentenceBarFullWidth, isTrue);
    });
  });

  group('na prancha', () {
    testWidgets('celular em pé: botões abaixo e Falar largo', (tester) async {
      _setScreen(tester, _phone);
      await _openBoard(tester);

      final speak = _speakButton(tester);
      expect(speak.top, greaterThan(tester.getRect(find.text(_hint)).bottom));
      expect(speak.width, greaterThan(180));
      expect(_inBar(find.text('Falar')), findsOneWidget);
      expect(find.byTooltip('Falar a frase'), findsOneWidget);
    });

    testWidgets('tablet: tudo na mesma linha', (tester) async {
      _setScreen(tester, _tablet);
      await _openBoard(tester);

      final hint = tester.getRect(find.text(_hint));
      expect(_speakButton(tester).left, greaterThan(hint.right));
      expect(_inBar(find.text('Falar')), findsNothing);
    });

    testWidgets('opção desligada: o celular fica como antes', (tester) async {
      _setScreen(tester, _phone);
      await _openBoard(tester, fullWidth: false);

      expect(_inBar(find.text('Falar')), findsNothing);
      expect(_speakButton(tester).width, lessThan(80));
    });

    testWidgets('a figura fica em cima da palavra e é maior', (tester) async {
      _setScreen(tester, _phone);
      final sentence = await _openBoard(tester);

      sentence.add(_water);
      await tester.pump();

      final image = tester.getRect(_inBar(find.byType(Image)));
      expect(image.width, 56);
      expect(
        image.bottom,
        lessThanOrEqualTo(tester.getRect(_inBar(find.text('Água'))).top),
      );
    });

    testWidgets('a primeira palavra não empurra a grade', (tester) async {
      _setScreen(tester, _phone);
      final sentence = await _openBoard(tester);
      final before = _speakButton(tester).top;

      sentence.add(_water);
      await tester.pump();

      expect(_speakButton(tester).top, moreOrLessEquals(before, epsilon: 0.5));
    });

    testWidgets('celular pequeno com texto a 200% não estoura', (tester) async {
      _setScreen(tester, const Size(360, 640), textScale: 2);
      final sentence = await _openBoard(tester);

      sentence
        ..add(_water)
        ..add(const SentenceItem(label: 'Quero', speech: 'Quero'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('nos Ajustes', () {
    testWidgets('no celular a opção aparece e desliga', (tester) async {
      _setScreen(tester, _phone);
      final settings = await _openSettings(tester);

      await tester.ensureVisible(find.text(_switchTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_switchTitle));
      await tester.pumpAndSettle();

      expect(settings.sentenceBarFullWidth, isFalse);
    });

    testWidgets('no tablet a opção não aparece', (tester) async {
      _setScreen(tester, _tablet);
      await _openSettings(tester);

      expect(find.text(_switchTitle), findsNothing);
    });
  });
}
