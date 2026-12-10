import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/about/credits_page.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_pdf_output.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_pdf_renderer.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_sheet.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

import '../../support/photo_fakes.dart';
import '../../support/unlock_edit_mode.dart';

class _FakeOutput implements BoardPdfOutput {
  final List<({String name, bool landscape})> printed = [];
  final List<({String fileName, Rect? origin})> shared = [];

  @override
  Future<bool> printPdf({
    required Uint8List bytes,
    required String name,
    required bool landscape,
  }) async {
    printed.add((name: name, landscape: landscape));
    return true;
  }

  @override
  Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
    Rect? origin,
  }) async {
    shared.add((fileName: fileName, origin: origin));
    return true;
  }
}

class _FakeRenderer implements BoardPdfRenderer {
  final List<BoardSheet> sheets = [];
  List<String> footer = const [];

  /// Preenchido = o desenho fica preso até o teste soltar.
  Completer<void>? gate;
  Exception? failure;

  @override
  Future<Uint8List> render(
    BoardSheet sheet, {
    required List<String> footerLines,
  }) async {
    sheets.add(sheet);
    footer = footerLines;
    final pending = gate;
    if (pending != null) await pending.future;
    final error = failure;
    if (error != null) throw error;
    return Uint8List.fromList([1, 2, 3]);
  }
}

class _App {
  final FakePhotoStore photos = FakePhotoStore();
  final _FakeOutput output = _FakeOutput();
  final _FakeRenderer renderer = _FakeRenderer();
  final EditModeController editMode = EditModeController();
}

/// Sobe o app com a prancha "Casa" (4 × 3) e já em modo de edição. A rede das
/// imagens está sempre fora do ar.
Future<_App> _pumpApp(
  WidgetTester tester, {
  List<CardContent> cards = const [CardContent(label: 'Água')],
}) async {
  final app = _App();
  final repository = InMemoryBoardRepository();
  final board = await repository.createBoard(name: 'Casa', gridRows: 3);
  for (final card in cards) {
    await repository.addCard(board.id, card);
  }
  final provider = ArasaacProvider(
    client: MockClient((_) async => http.Response('[]', 404)),
  );
  final root = Directory.systemTemp.createTempSync('privox_pdf_');
  addTearDown(() => root.deleteSync(recursive: true));

  await tester.pumpWidget(
    AppScope(
      settings: SettingsController(),
      boards: repository,
      symbols: provider,
      symbolImages: SymbolImageStore(
        root: root,
        provider: provider,
        client: MockClient((_) async => throw http.ClientException('sem rede')),
      ),
      editMode: app.editMode,
      photos: app.photos,
      pdfRenderer: app.renderer,
      pdfOutput: app.output,
      child: const PrifonoApp(),
    ),
  );
  await tester.pumpAndSettle();
  await unlockEditMode(tester);
  return app;
}

Future<void> _choose(WidgetTester tester, String item) async {
  await tester.tap(find.byTooltip('Mais opções de Casa'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
}

const _photoPhrase =
    'As fotografias incorporadas pelo usuário são conteúdos independentes e '
    'não fazem parte dos recursos do ARASAAC.';

const _waterWithPicture = CardContent(
  label: 'Água',
  symbol: SymbolRef(source: SymbolRef.arasaac, id: '2265'),
);

void main() {
  group('menu da prancha: PDF', () {
    testWidgets('oferece imprimir e compartilhar entre editar e excluir', (
      tester,
    ) async {
      await _pumpApp(tester);

      await tester.tap(find.byTooltip('Mais opções de Casa'));
      await tester.pumpAndSettle();

      final tops = [
        for (final item in ['Editar', 'Imprimir', 'Compartilhar PDF', 'Excluir'])
          tester.getTopLeft(find.text(item)).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
    });

    testWidgets('imprimir usa o nome e a orientação; só texto, sem rodapé', (
      tester,
    ) async {
      final app = await _pumpApp(tester);

      await _choose(tester, 'Imprimir');

      expect(app.output.printed, [(name: 'Casa', landscape: true)]);
      expect(app.output.shared, isEmpty);
      expect(app.renderer.sheets.single.cells.single.label, 'Água');
      expect(app.renderer.footer, isEmpty);
    });

    testWidgets('com pictograma: rodapé de licença, sem a frase das fotos', (
      tester,
    ) async {
      final app = await _pumpApp(tester, cards: const [_waterWithPicture]);

      await _choose(tester, 'Imprimir');
      await tester.tap(find.text('Continuar mesmo assim'));
      await tester.pumpAndSettle();

      final footer = app.renderer.footer.join(' ');
      expect(footer, contains('Sergio Palao'));
      expect(footer, contains('CC BY-NC-SA'));
      expect(footer, isNot(contains(_photoPhrase)));
    });

    testWidgets('só com foto: o rodapé é apenas a frase das fotos', (
      tester,
    ) async {
      final name = FakePhotoStore.nameOf(1);
      final app = await _pumpApp(
        tester,
        cards: [CardContent(label: 'Mamãe', imagePath: name)],
      );
      app.photos.files[name] = Uint8List.fromList([0xFF, 0xD8, 0xFF, 7]);

      await _choose(tester, 'Imprimir');

      expect(app.renderer.footer, [_photoPhrase]);
      expect(app.renderer.sheets.single.cells.single.image, isNotNull);
      expect(app.output.printed, hasLength(1));
    });

    testWidgets('foto e pictograma: licença primeiro, frase das fotos no fim', (
      tester,
    ) async {
      final name = FakePhotoStore.nameOf(1);
      final app = await _pumpApp(
        tester,
        cards: [
          _waterWithPicture,
          CardContent(label: 'Mamãe', imagePath: name),
        ],
      );
      app.photos.files[name] = Uint8List.fromList([0xFF, 0xD8, 0xFF, 7]);

      await _choose(tester, 'Compartilhar PDF');
      await tester.tap(find.text('Continuar mesmo assim'));
      await tester.pumpAndSettle();

      expect(app.renderer.footer.first, contains('Sergio Palao'));
      expect(app.renderer.footer.last, _photoPhrase);
      expect(app.output.shared, hasLength(1));
    });

    testWidgets('foto que sumiu: o aviso fala em imagens, não só pictogramas', (
      tester,
    ) async {
      final app = await _pumpApp(
        tester,
        cards: [
          CardContent(label: 'Mamãe', imagePath: FakePhotoStore.nameOf(3)),
        ],
      );

      await _choose(tester, 'Imprimir');
      expect(find.text('Faltam imagens'), findsOneWidget);
      expect(find.textContaining('1 card sairá sem a imagem'), findsOneWidget);

      await tester.tap(find.text('Continuar mesmo assim'));
      await tester.pumpAndSettle();

      expect(app.renderer.footer, isEmpty);
      expect(app.output.printed, hasLength(1));
    });

    testWidgets('compartilhar entrega o arquivo .pdf', (tester) async {
      final app = await _pumpApp(tester);

      await _choose(tester, 'Compartilhar PDF');

      expect(app.output.shared.single.fileName, 'Casa.pdf');
      expect(app.output.shared.single.origin, isNotNull);
      expect(app.output.printed, isEmpty);
    });

    testWidgets('prancha sem cards: avisa e não gera', (tester) async {
      final app = await _pumpApp(tester, cards: const []);

      await _choose(tester, 'Imprimir');

      expect(
        find.textContaining('Esta prancha ainda não tem cards'),
        findsOneWidget,
      );
      expect(app.renderer.sheets, isEmpty);
      expect(app.output.printed, isEmpty);
    });

    testWidgets('falta pictograma: pergunta, e Cancelar não gera nada', (
      tester,
    ) async {
      final app = await _pumpApp(tester, cards: const [_waterWithPicture]);

      await _choose(tester, 'Imprimir');
      expect(find.text('Faltam pictogramas'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(app.renderer.sheets, isEmpty);
      expect(app.output.printed, isEmpty);
    });

    testWidgets('falta pictograma: continuar gera sem a figura', (
      tester,
    ) async {
      final app = await _pumpApp(tester, cards: const [_waterWithPicture]);

      await _choose(tester, 'Imprimir');
      await tester.tap(find.text('Continuar mesmo assim'));
      await tester.pumpAndSettle();

      expect(app.renderer.sheets.single.cells.single.image, isNull);
      expect(app.output.printed, hasLength(1));
    });

    testWidgets('falha ao gerar mostra aviso e permite tentar de novo', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      app.renderer.failure = Exception('sem fonte');

      await _choose(tester, 'Imprimir');

      expect(
        find.text('Não foi possível gerar o PDF. Tente novamente.'),
        findsOneWidget,
      );
      expect(app.output.printed, isEmpty);

      app.renderer.failure = null;
      await _choose(tester, 'Imprimir');

      expect(app.output.printed, hasLength(1));
    });

    testWidgets('se a edição travar durante o preparo, nada é aberto', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      final gate = app.renderer.gate = Completer<void>();

      await _choose(tester, 'Imprimir');
      app.editMode.lock();
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();

      expect(app.renderer.sheets, hasLength(1));
      expect(app.output.printed, isEmpty);
    });

    testWidgets('o aviso de preparo fica enquanto o PDF demora', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      final gate = app.renderer.gate = Completer<void>();

      await _choose(tester, 'Imprimir');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.text('Preparando o PDF…'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Preparando o PDF…'), findsNothing);
    });

    testWidgets('um segundo pedido durante o preparo é ignorado', (
      tester,
    ) async {
      final app = await _pumpApp(tester);
      final gate = app.renderer.gate = Completer<void>();

      await _choose(tester, 'Imprimir');
      await _choose(tester, 'Compartilhar PDF');
      gate.complete();
      await tester.pumpAndSettle();

      expect(app.renderer.sheets, hasLength(1));
      expect(app.output.printed, hasLength(1));
      expect(app.output.shared, isEmpty);
    });
  });

  testWidgets('Sobre e créditos tem o botão Licenças', (tester) async {
    // Sem os coletores do sistema: a lista de pacotes não é o que se testa.
    LicenseRegistry.reset();
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CreditsPage(),
      ),
    );

    await tester.ensureVisible(find.text('Licenças'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Licenças'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(LicensePage), findsOneWidget);
  });
}
