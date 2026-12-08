import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/card_face_layout.dart';
import 'package:prifono_caa/features/boards/presentation/board_page.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

const _portrait = Size(411, 914);
const _landscape = Size(914, 411);
const _symbol = SymbolRef(source: SymbolRef.arasaac, id: '2349');

void _setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Abre uma prancha 4×4 com um card de pictograma e devolve o card.
Future<BoardCard> _openBoard(
  WidgetTester tester, {
  bool linked = false,
}) async {
  final boards = InMemoryBoardRepository();
  final other = await boards.createBoard(name: 'Outra');
  final board = await boards.createBoard(
    name: 'Casa',
    gridColumns: 4,
    gridRows: 4,
  );
  final card = await boards.addCard(
    board.id,
    CardContent(
      label: 'Água',
      symbol: _symbol,
      linkBoardId: linked ? other.id : null,
    ),
  );
  final provider = ArasaacProvider(
    client: MockClient((_) async => http.Response('[]', 404)),
  );
  final root = Directory.systemTemp.createTempSync('privox_face_');
  addTearDown(() => root.deleteSync(recursive: true));

  await tester.pumpWidget(
    AppScope(
      settings: SettingsController(),
      boards: boards,
      symbols: provider,
      symbolImages: SymbolImageStore(root: root, provider: provider),
      child: const PrifonoApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Casa'));
  await tester.pumpAndSettle();
  return card;
}

Finder _inCard(BoardCard card, Finder matching) {
  return find.descendant(
    of: find.byKey(BoardPage.cardKey(card.id)),
    matching: matching,
  );
}

void main() {
  group('quando a imagem vai para o lado (ADR-063)', () {
    bool beside(double width, double height) =>
        CardFaceLayout.imageBeside(width: width, height: height);

    test('só em célula baixa e bem mais larga que alta', () {
      expect(beside(214, 43), isTrue); // celular deitado
      expect(beside(87, 120), isFalse); // celular em pé
      expect(beside(300, 150), isFalse); // tablet
      expect(beside(90, 60), isFalse); // baixa, mas não larga o bastante
    });
  });

  group('card na prancha', () {
    testWidgets('celular deitado: imagem ao lado do nome', (tester) async {
      _setScreen(tester, _landscape);
      final card = await _openBoard(tester);

      final image = tester.getRect(_inCard(card, find.byType(Image)));
      final label = tester.getRect(_inCard(card, find.text('Água')));
      expect(image.right, lessThanOrEqualTo(label.left));
      expect(image.height, greaterThan(30));
    });

    testWidgets('celular em pé: imagem em cima, como antes', (tester) async {
      _setScreen(tester, _portrait);
      final card = await _openBoard(tester);

      final image = tester.getRect(_inCard(card, find.byType(Image)));
      final label = tester.getRect(_inCard(card, find.text('Água')));
      expect(image.bottom, lessThanOrEqualTo(label.top));
    });

    testWidgets('card com link: a pasta não cobre o nome', (tester) async {
      _setScreen(tester, _landscape);
      final card = await _openBoard(tester, linked: true);

      final folder = tester.getRect(
        _inCard(card, find.byIcon(Icons.folder_outlined)),
      );
      final label = tester.getRect(_inCard(card, find.text('Água')));
      expect(folder.overlaps(label), isFalse);
    });

    testWidgets('deitado com texto a 200%: uma linha, sem estourar', (
      tester,
    ) async {
      _setScreen(tester, const Size(800, 360));
      final card = await _openBoard(tester);

      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(_inCard(card, find.text('Água')));
      expect(text.maxLines, 1);
    });
  });
}
