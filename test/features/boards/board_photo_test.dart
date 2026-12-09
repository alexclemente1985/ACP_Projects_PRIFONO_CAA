import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

import '../../support/photo_fakes.dart';

const List<int> _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3];
const SymbolRef _symbol = SymbolRef(source: SymbolRef.arasaac, id: '2265');

/// Caminhos dos arquivos que as imagens de arquivo da tela estão mostrando.
/// A barra de frase usa `cacheWidth`, que embrulha o `FileImage` num
/// `ResizeImage`: abrimos o embrulho antes de olhar.
List<String> _shownFiles(WidgetTester tester) {
  final files = <String>[];
  for (final image in tester.widgetList<Image>(find.byType(Image))) {
    var provider = image.image;
    if (provider is ResizeImage) provider = provider.imageProvider;
    if (provider is FileImage) files.add(provider.file.path);
  }
  return files;
}

/// Sobe o app com a prancha "Casa" e a abre.
Future<SymbolImageStore> _openBoard(
  WidgetTester tester,
  List<CardContent> cards, {
  FakePhotoStore? photos,
}) async {
  final repository = InMemoryBoardRepository();
  final board = await repository.createBoard(name: 'Casa');
  for (final card in cards) {
    await repository.addCard(board.id, card);
  }
  final client = MockClient((_) async => http.Response.bytes(_png, 200));
  final provider = ArasaacProvider(client: client);
  final root = Directory.systemTemp.createTempSync('privox_prancha_foto_');
  addTearDown(() => root.deleteSync(recursive: true));
  final images = SymbolImageStore(
    root: root,
    provider: provider,
    client: client,
  );

  await tester.pumpWidget(
    AppScope(
      settings: SettingsController(),
      boards: repository,
      symbols: provider,
      symbolImages: images,
      photos: photos ?? FakePhotoStore(),
      child: const PrifonoApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Casa'));
  await tester.pumpAndSettle();
  return images;
}

void main() {
  final photo = FakePhotoStore.nameOf(7);

  group('foto na prancha (E9-2)', () {
    testWidgets('o card mostra o arquivo da foto', (tester) async {
      await _openBoard(tester, [CardContent(label: 'Mamãe', imagePath: photo)]);

      final files = _shownFiles(tester);
      expect(files, hasLength(1));
      expect(files.single, endsWith(photo));
    });

    testWidgets('a foto vence o pictograma, se o card tiver os dois', (
      tester,
    ) async {
      await _openBoard(tester, [
        CardContent(label: 'Mamãe', imagePath: photo, symbol: _symbol),
      ]);

      final files = _shownFiles(tester);
      expect(files, hasLength(1));
      expect(files.single, endsWith(photo));
    });

    testWidgets('nome de foto inválido vale como "sem foto"', (tester) async {
      await _openBoard(tester, const [
        CardContent(label: 'Mamãe', imagePath: '../../etc/passwd'),
      ]);

      expect(find.text('Mamãe'), findsOneWidget);
      expect(_shownFiles(tester), isEmpty);
    });

    testWidgets('tocar no card põe a foto também na barra de frase', (
      tester,
    ) async {
      await _openBoard(tester, [CardContent(label: 'Mamãe', imagePath: photo)]);

      await tester.tap(find.text('Mamãe'));
      await tester.pumpAndSettle();

      final files = _shownFiles(tester);
      expect(files, hasLength(2));
      expect(files, everyElement(endsWith(photo)));
    });
  });

  group('pictograma que chega depois (E9-2)', () {
    testWidgets('a prancha aberta passa a ler o arquivo quando ele chega', (
      tester,
    ) async {
      final images = await _openBoard(tester, const [
        CardContent(label: 'Água', symbol: _symbol),
      ]);
      // Ainda não baixou: a imagem está marcada como "arquivo ausente".
      expect(find.byKey(const ValueKey<bool>(false)), findsOneWidget);
      expect(find.byKey(const ValueKey<bool>(true)), findsNothing);

      await tester.runAsync(() => images.ensure(_symbol));
      await tester.pump();

      expect(find.byKey(const ValueKey<bool>(true)), findsOneWidget);
      expect(find.byKey(const ValueKey<bool>(false)), findsNothing);
    });
  });
}
