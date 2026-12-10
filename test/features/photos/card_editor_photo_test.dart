import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/app/app_scope.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/card_size_rules.dart';
import 'package:prifono_caa/features/boards/presentation/card_editor_page.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';
import 'package:prifono_caa/features/photos/domain/photo_source.dart';
import 'package:prifono_caa/features/settings/settings_controller.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

import '../../support/photo_fakes.dart';

const SymbolRef _symbol = SymbolRef(source: SymbolRef.arasaac, id: '2265');

/// Relógio que só anda quando o teste manda.
class _Clock {
  DateTime now = DateTime(2026, 12, 9, 10);
}

/// Tudo o que um teste do editor com foto precisa olhar.
class _Host {
  _Host() {
    editMode = EditModeController(clock: () => clock.now)..enter();
  }

  final _Clock clock = _Clock();
  final FakePhotoStore photos = FakePhotoStore();
  final FakePhotoPicker picker = FakePhotoPicker();
  final FakePhotoProcessor processor = FakePhotoProcessor();
  final SettingsController settings = SettingsController();
  late final EditModeController editMode;

  /// Conteúdos entregues ao "Salvar".
  final List<CardContent> saved = [];
}

/// Abre o editor (em modo de edição) dentro de um app com as peças falsas.
Future<void> _openEditor(
  WidgetTester tester,
  _Host host, {
  CardContent? initial,
}) async {
  final provider = ArasaacProvider(
    client: MockClient((_) async => http.Response('[]', 404)),
  );
  final symbolsRoot = Directory.systemTemp.createTempSync('privox_editor_foto_');
  addTearDown(() => symbolsRoot.deleteSync(recursive: true));
  await tester.pumpWidget(
    AppScope(
      settings: host.settings,
      boards: InMemoryBoardRepository(),
      symbols: provider,
      symbolImages: SymbolImageStore(root: symbolsRoot, provider: provider),
      editMode: host.editMode,
      photos: host.photos,
      photoPicker: host.picker,
      photoProcessor: host.processor,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CardEditorPage(
                      initial: initial,
                      gridSpace: () => const CardGridSpace(
                        columns: 4,
                        rows: 3,
                        origin: CardPlacement(col: 0, row: 0),
                        others: [],
                      ),
                      onSave: (content, size) async => host.saved.add(content),
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

/// "Foto" → escolhe [option] no diálogo ("Tirar foto" ou "Escolher da
/// galeria") e espera tudo terminar.
Future<void> _addPhoto(
  WidgetTester tester, {
  String button = 'Foto',
  String option = 'Escolher da galeria',
}) async {
  await tester.tap(find.text(button));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option));
  await tester.pumpAndSettle();
}

Future<void> _dismissNotice(WidgetTester tester) async {
  await tester.tap(find.text('Entendi'));
  await tester.pumpAndSettle();
}

/// Caminhos dos arquivos que as imagens FileImage da tela estão mostrando.
List<String> _shownFiles(WidgetTester tester) {
  final files = <String>[];
  for (final image in tester.widgetList<Image>(find.byType(Image))) {
    var provider = image.image;
    if (provider is ResizeImage) provider = provider.imageProvider;
    if (provider is FileImage) files.add(provider.file.path);
  }
  return files;
}

const String _firstNotice = 'As fotos ficam neste aparelho';

void main() {
  group('botão Foto', () {
    testWidgets('a galeria põe a foto no card, com aviso na primeira vez', (
      tester,
    ) async {
      final host = _Host();
      await _openEditor(tester, host);

      await tester.tap(find.text('Foto'));
      await tester.pumpAndSettle();
      expect(find.text('Foto do card'), findsOneWidget);
      expect(find.text('Tirar foto'), findsOneWidget);
      expect(find.text('Escolher da galeria'), findsOneWidget);

      await tester.tap(find.text('Escolher da galeria'));
      await tester.pumpAndSettle();

      expect(host.picker.calls, [PhotoSource.gallery]);
      expect(host.processor.calls, 1);
      expect(host.photos.saved, [FakePhotoStore.nameOf(0)]);
      expect(find.text(_firstNotice), findsOneWidget);

      await _dismissNotice(tester);
      expect(find.text('Trocar foto'), findsOneWidget);
      expect(find.text('Remover foto'), findsOneWidget);
      expect(find.text('Foto adicionada ao card.'), findsOneWidget);
      expect(_shownFiles(tester).single, endsWith(FakePhotoStore.nameOf(0)));
      expect(host.settings.photoNoticeSeen, isTrue);
    });

    testWidgets('o aviso fala em direitos de uso e pessoas reconhecíveis', (
      tester,
    ) async {
      final host = _Host();
      await _openEditor(tester, host);

      await _addPhoto(tester);

      expect(
        find.textContaining('Use apenas fotos que você tem direito de usar'),
        findsOneWidget,
      );
      expect(find.textContaining('pessoas reconhecíveis'), findsOneWidget);
    });

    testWidgets('"Tirar foto" abre a câmera', (tester) async {
      final host = _Host();
      await _openEditor(tester, host);

      await _addPhoto(tester, option: 'Tirar foto');

      expect(host.picker.calls, [PhotoSource.camera]);
      expect(host.photos.saved, hasLength(1));
    });

    testWidgets('o aviso só aparece uma vez', (tester) async {
      final host = _Host();
      await _openEditor(tester, host);
      await _addPhoto(tester);
      await _dismissNotice(tester);

      await _addPhoto(tester, button: 'Trocar foto');

      expect(find.text(_firstNotice), findsNothing);
      expect(host.photos.saved, hasLength(2));
    });

    testWidgets('quem já viu o aviso em outra abertura não o vê de novo', (
      tester,
    ) async {
      final host = _Host();
      await host.settings.markPhotoNoticeSeen();
      await _openEditor(tester, host);

      await _addPhoto(tester);

      expect(find.text(_firstNotice), findsNothing);
      expect(find.text('Trocar foto'), findsOneWidget);
    });

    testWidgets('desistir do seletor não muda nada', (tester) async {
      final host = _Host();
      host.picker.result = null;
      await _openEditor(tester, host);

      await _addPhoto(tester);

      expect(host.processor.calls, 0);
      expect(host.photos.saved, isEmpty);
      expect(find.text(_firstNotice), findsNothing);
      expect(find.text('Foto'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('seletor que não abre avisa e não muda nada', (tester) async {
      final host = _Host();
      host.picker.error = const PhotoException(PhotoError.pickerFailed);
      await _openEditor(tester, host);

      await _addPhoto(tester, option: 'Tirar foto');

      expect(
        find.text('Não foi possível abrir a câmera ou a galeria. Tente de novo.'),
        findsOneWidget,
      );
      expect(host.photos.saved, isEmpty);
      expect(find.text('Foto'), findsOneWidget);
      expect(host.editMode.isSuspended, isFalse);
    });

    testWidgets('imagem ilegível avisa e não muda nada', (tester) async {
      final host = _Host();
      host.processor.failure = PhotoError.unreadable;
      await _openEditor(tester, host);

      await _addPhoto(tester);

      expect(
        find.text('Não foi possível ler esta imagem. Escolha outra.'),
        findsOneWidget,
      );
      expect(host.photos.saved, isEmpty);
      expect(find.text(_firstNotice), findsNothing);
      expect(host.settings.photoNoticeSeen, isFalse);
    });

    testWidgets('imagem grande demais avisa', (tester) async {
      final host = _Host();
      host.processor.failure = PhotoError.tooLarge;
      await _openEditor(tester, host);

      await _addPhoto(tester);

      expect(
        find.text('Esta imagem é grande demais. Escolha outra.'),
        findsOneWidget,
      );
    });
  });

  group('salvar', () {
    testWidgets('o card sai com a foto e sem pictograma', (tester) async {
      final host = _Host();
      await _openEditor(tester, host);
      await _addPhoto(tester);
      await _dismissNotice(tester);
      await tester.enterText(find.byType(TextFormField).first, 'Mamãe');

      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(host.saved.single.label, 'Mamãe');
      expect(host.saved.single.imagePath, FakePhotoStore.nameOf(0));
      expect(host.saved.single.symbol, isNull);
      // A foto agora é do card: o editor não a apaga ao fechar.
      expect(host.photos.deleted, isEmpty);
      expect(find.byType(CardEditorPage), findsNothing);
    });

    testWidgets('a foto troca o pictograma que o card tinha', (tester) async {
      final host = _Host();
      await _openEditor(
        tester,
        host,
        initial: const CardContent(label: 'Água', symbol: _symbol),
      );
      expect(find.text('Remover pictograma'), findsOneWidget);

      await _addPhoto(tester);
      await _dismissNotice(tester);

      expect(find.text('Remover pictograma'), findsNothing);
      expect(find.text('Escolher pictograma'), findsOneWidget);
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(host.saved.single.symbol, isNull);
      expect(host.saved.single.imagePath, FakePhotoStore.nameOf(0));
    });

    testWidgets('remover a foto antiga deixa o card sem imagem', (
      tester,
    ) async {
      final host = _Host();
      final old = FakePhotoStore.nameOf(5);
      await _openEditor(
        tester,
        host,
        initial: CardContent(label: 'Mamãe', imagePath: old),
      );
      expect(find.text('Trocar foto'), findsOneWidget);

      await tester.tap(find.text('Remover foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(host.saved.single.imagePath, isNull);
      // Quem apaga a foto antiga é a arrumação da abertura do app.
      expect(host.photos.deleted, isEmpty);
    });

    testWidgets('sair sem salvar apaga a foto que acabou de ser tirada', (
      tester,
    ) async {
      final host = _Host();
      await _openEditor(tester, host);
      await _addPhoto(tester);
      await _dismissNotice(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(host.saved, isEmpty);
      expect(host.photos.deleted, [FakePhotoStore.nameOf(0)]);
    });
  });

  group('aviso de muitas fotos', () {
    testWidgets('acima de 20 MB, no Android, avisa (e não repete o outro)', (
      tester,
    ) async {
      final host = _Host();
      host.photos.total = 21 * 1024 * 1024;
      await _openEditor(tester, host);

      await _addPhoto(tester);

      expect(find.text('Muitas fotos guardadas'), findsOneWidget);
      expect(find.textContaining('21 MB'), findsOneWidget);
      expect(find.text(_firstNotice), findsNothing);
      await _dismissNotice(tester);
    });

    testWidgets('exatamente 20 MB ainda não avisa', (tester) async {
      final host = _Host();
      host.photos.total = 20 * 1024 * 1024;
      await _openEditor(tester, host);

      await _addPhoto(tester);

      expect(find.text('Muitas fotos guardadas'), findsNothing);
      expect(find.text(_firstNotice), findsOneWidget);
    });

    testWidgets('no iPhone não há esse limite: só o aviso comum', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final host = _Host();
        host.photos.total = 50 * 1024 * 1024;
        await _openEditor(tester, host);

        await _addPhoto(tester);

        expect(find.text('Muitas fotos guardadas'), findsNothing);
        expect(find.text(_firstNotice), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('com a câmera na frente (bloqueio da edição)', () {
    testWidgets('a edição fica suspensa enquanto o seletor está aberto', (
      tester,
    ) async {
      final host = _Host();
      host.picker.gate = Completer<void>();
      await _openEditor(tester, host);

      await tester.tap(find.text('Foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tirar foto'));
      await tester.pumpAndSettle();

      expect(host.editMode.isSuspended, isTrue);
      expect(host.photos.saved, isEmpty);

      host.picker.gate!.complete();
      await tester.pumpAndSettle();

      expect(host.editMode.isSuspended, isFalse);
      expect(host.photos.saved, hasLength(1));
      expect(find.byType(CardEditorPage), findsOneWidget);
    });

    testWidgets('voltar em até 2 minutos mantém o editor e a foto', (
      tester,
    ) async {
      final host = _Host();
      host.picker.gate = Completer<void>();
      await _openEditor(tester, host);
      await tester.tap(find.text('Foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Escolher da galeria'));
      await tester.pumpAndSettle();

      host.clock.now = host.clock.now.add(const Duration(minutes: 2));
      host.picker.gate!.complete();
      await tester.pumpAndSettle();

      expect(host.editMode.isEditing, isTrue);
      expect(find.byType(CardEditorPage), findsOneWidget);
      expect(host.photos.saved, hasLength(1));
    });

    testWidgets('demorar mais de 2 minutos trava e fecha o editor', (
      tester,
    ) async {
      final host = _Host();
      host.picker.gate = Completer<void>();
      await _openEditor(tester, host);
      await tester.tap(find.text('Foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Escolher da galeria'));
      await tester.pumpAndSettle();

      host.clock.now = host.clock.now.add(const Duration(minutes: 3));
      host.picker.gate!.complete();
      await tester.pumpAndSettle();

      expect(host.editMode.isEditing, isFalse);
      expect(find.byType(CardEditorPage), findsNothing);
      // A foto nem chega a ser preparada nem gravada.
      expect(host.processor.calls, 0);
      expect(host.photos.saved, isEmpty);
      expect(host.saved, isEmpty);
    });
  });
}
