import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/presentation/card_draft_controller.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

import '../../support/photo_fakes.dart';

final Uint8List _png = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  1, 2, 3,
]);
final Uint8List _source = Uint8List.fromList([1, 2, 3]);

const SymbolRef _symbol = SymbolRef(source: SymbolRef.arasaac, id: '2265');

void main() {
  late Directory temp;
  late PhotoStore store;
  late FakePhotoProcessor processor;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('privox_rascunho_foto_');
    addTearDown(() => temp.deleteSync(recursive: true));
    store = PhotoStore(root: Directory(p.join(temp.path, 'photos')));
    processor = FakePhotoProcessor();
  });

  CardDraftController draft({CardContent? initial, bool withStore = true}) {
    final client = MockClient((_) async => http.Response.bytes(_png, 200));
    final controller = CardDraftController(
      images: SymbolImageStore(
        root: Directory(p.join(temp.path, 'symbols')),
        provider: ArasaacProvider(client: client),
        client: client,
      ),
      photos: withStore ? store : null,
      processor: processor,
      initial: initial,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  /// Nomes das fotos que estão na pasta agora.
  Set<String> onDisk() {
    final root = Directory(p.join(temp.path, 'photos'));
    if (!root.existsSync()) return {};
    return {for (final file in root.listSync()) p.basename(file.path)};
  }

  /// Dá tempo às apagadas "sem esperar" (`unawaited`) de terminarem.
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

  group('foto no rascunho', () {
    test('card novo não tem foto', () {
      final controller = draft();

      expect(controller.hasPhoto, isFalse);
      expect(controller.hasImage, isFalse);
      expect(controller.isProcessingPhoto, isFalse);
    });

    test('adicionar grava a foto e o conteúdo leva só o nome', () async {
      final controller = draft();

      final error = await controller.addPhoto(_source);

      expect(error, isNull);
      expect(controller.hasPhoto, isTrue);
      expect(controller.hasImage, isTrue);
      final content = controller.buildContent(label: 'Mamãe', speechText: '');
      expect(PhotoStore.isValidName(content.imagePath!), isTrue);
      expect(onDisk(), {content.imagePath});
      expect(controller.imageFile!.path, endsWith(content.imagePath!));
      expect(content.symbol, isNull);
    });

    test('enquanto prepara, não se salva, e avisa quem escuta', () async {
      final controller = draft();
      var notifications = 0;
      controller.addListener(() => notifications++);

      final pending = controller.addPhoto(_source);
      expect(controller.isProcessingPhoto, isTrue);
      expect(controller.canSave, isFalse);
      expect(
        () => controller.buildContent(label: 'x', speechText: ''),
        throwsStateError,
      );

      await pending;

      expect(controller.isProcessingPhoto, isFalse);
      expect(controller.canSave, isTrue);
      expect(notifications, greaterThanOrEqualTo(2));
    });

    test('foto ilegível devolve o motivo e não muda nada', () async {
      processor.failure = PhotoError.unreadable;
      final controller = draft(
        initial: const CardContent(label: 'Água', symbol: _symbol),
      );

      final error = await controller.addPhoto(_source);

      expect(error, PhotoError.unreadable);
      expect(controller.hasPhoto, isFalse);
      expect(controller.symbol, _symbol);
      expect(controller.canSave, isTrue);
      expect(onDisk(), isEmpty);
    });

    test('sem espaço para gravar vira "não guardou"', () async {
      // A pasta das fotos é um ARQUIVO: criar a pasta falha.
      File(p.join(temp.path, 'photos')).writeAsStringSync('x');
      final controller = draft();

      final error = await controller.addPhoto(_source);

      expect(error, PhotoError.saveFailed);
      expect(controller.hasPhoto, isFalse);
      expect(controller.canSave, isTrue);
    });

    test('sem pasta de fotos, adicionar é erro de programação', () async {
      final controller = draft(withStore: false);

      await expectLater(controller.addPhoto(_source), throwsStateError);
    });

    test('card que já tinha foto a mantém ao salvar', () {
      final name = FakePhotoStore.nameOf(1);
      final controller = draft(
        initial: CardContent(label: 'Mamãe', imagePath: name),
      );

      expect(controller.hasPhoto, isTrue);
      expect(
        controller.buildContent(label: 'Mamãe', speechText: '').imagePath,
        name,
      );
    });
  });

  group('uma imagem por card', () {
    test('a foto tira o pictograma', () async {
      final controller = draft(
        initial: const CardContent(label: 'Água', symbol: _symbol),
      );

      await controller.addPhoto(_source);

      expect(controller.symbol, isNull);
      expect(controller.symbolStatus, SymbolDownloadStatus.none);
      final content = controller.buildContent(label: 'Água', speechText: '');
      expect(content.symbol, isNull);
      expect(content.imagePath, isNotNull);
    });

    test('o pictograma tira a foto e apaga o arquivo recém-criado', () async {
      final controller = draft();
      await controller.addPhoto(_source);
      final name = controller.buildContent(label: 'x', speechText: '').imagePath!;

      await controller.selectSymbol(_symbol);
      await settle();

      final content = controller.buildContent(label: 'x', speechText: '');
      expect(content.imagePath, isNull);
      expect(content.symbol, _symbol);
      expect(onDisk().contains(name), isFalse);
    });

    test('escolher o pictograma não apaga a foto que o card já tinha', () async {
      final existing = await store.save(Uint8List.fromList([7]));
      final controller = draft(
        initial: CardContent(label: 'Mamãe', imagePath: existing),
      );

      await controller.selectSymbol(_symbol);
      await settle();

      expect(controller.hasPhoto, isFalse);
      // Sair do editor sem salvar ainda deixa o card como estava.
      expect(onDisk(), {existing});
    });

    test('um download de pictograma em andamento não volta depois da foto',
        () async {
      final gate = Completer<void>();
      final client = MockClient((_) async {
        await gate.future;
        return http.Response.bytes(_png, 200);
      });
      final controller = CardDraftController(
        images: SymbolImageStore(
          root: Directory(p.join(temp.path, 'symbols')),
          provider: ArasaacProvider(client: client),
          client: client,
        ),
        photos: store,
        processor: processor,
      );
      addTearDown(controller.dispose);

      final selecting = controller.selectSymbol(_symbol);
      await controller.addPhoto(_source);
      gate.complete();
      await selecting;

      expect(controller.symbol, isNull);
      expect(controller.symbolStatus, SymbolDownloadStatus.none);
      expect(controller.hasPhoto, isTrue);
      expect(controller.canSave, isTrue);
    });
  });

  group('remover e trocar', () {
    test('remover a foto recém-criada apaga o arquivo', () async {
      final controller = draft();
      await controller.addPhoto(_source);

      controller.removePhoto();
      await settle();

      expect(controller.hasPhoto, isFalse);
      expect(
        controller.buildContent(label: 'x', speechText: '').imagePath,
        isNull,
      );
      expect(onDisk(), isEmpty);
    });

    test('remover a foto antiga só a tira do card, sem apagar o arquivo',
        () async {
      final existing = await store.save(Uint8List.fromList([7]));
      final controller = draft(
        initial: CardContent(label: 'Mamãe', imagePath: existing),
      );

      controller.removePhoto();
      await settle();

      expect(controller.hasPhoto, isFalse);
      expect(onDisk(), {existing});
    });

    test('trocar a foto apaga a recém-criada anterior e guarda a nova',
        () async {
      final controller = draft();
      await controller.addPhoto(_source);
      final first = controller.buildContent(label: 'x', speechText: '').imagePath!;

      await controller.addPhoto(_source);
      await settle();

      final second = controller.buildContent(label: 'x', speechText: '').imagePath!;
      expect(second, isNot(first));
      expect(onDisk(), {second});
    });
  });

  group('ao fechar o editor', () {
    test('sem salvar, as fotos criadas aqui saem do disco', () async {
      final controller = draft();
      await controller.addPhoto(_source);
      expect(onDisk(), hasLength(1));

      controller.dispose();
      await settle();

      expect(onDisk(), isEmpty);
    });

    test('salvo, a foto do card fica', () async {
      final controller = draft();
      await controller.addPhoto(_source);
      final name = controller.buildContent(label: 'x', speechText: '').imagePath!;

      controller
        ..markSaved()
        ..dispose();
      await settle();

      expect(onDisk(), {name});
    });

    test('salvo, mas com fotos trocadas no caminho: só a final fica', () async {
      final controller = draft();
      await controller.addPhoto(_source);
      await controller.addPhoto(_source);
      await controller.addPhoto(_source);
      final last = controller.buildContent(label: 'x', speechText: '').imagePath!;

      controller
        ..markSaved()
        ..dispose();
      await settle();

      expect(onDisk(), {last});
    });

    test('a foto antiga do card nunca é apagada pelo rascunho', () async {
      final existing = await store.save(Uint8List.fromList([7]));
      final controller = draft(
        initial: CardContent(label: 'Mamãe', imagePath: existing),
      );

      controller.dispose();
      await settle();

      expect(onDisk(), {existing});
    });

    test('fechar durante o preparo apaga a foto que chegar depois', () async {
      final controller = draft();

      final pending = controller.addPhoto(_source);
      controller.dispose();
      await pending;
      await settle();

      expect(onDisk(), isEmpty);
    });
  });
}
