import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:prifono_caa/app/library_maintenance.dart';
import 'package:prifono_caa/features/boards/data/in_memory_board_repository.dart';
import 'package:prifono_caa/features/boards/domain/board.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/photos/data/photo_store.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

const List<int> _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1];
const SymbolRef _symbol = SymbolRef(source: SymbolRef.arasaac, id: '2349');

class _BrokenRepository extends InMemoryBoardRepository {
  @override
  Future<List<Board>> listAllBoards() =>
      throw Exception('banco indisponível');
}

void main() {
  late Directory temp;
  late PhotoStore photos;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('privox_arrumacao_');
    addTearDown(() => temp.deleteSync(recursive: true));
    photos = PhotoStore(root: Directory(p.join(temp.path, 'photos')));
  });

  SymbolImageStore symbols({bool online = true}) {
    return SymbolImageStore(
      root: Directory(p.join(temp.path, 'symbols')),
      provider: ArasaacProvider(),
      client: MockClient((request) async {
        if (!online) throw http.ClientException('sem rede');
        return http.Response.bytes(_png, 200);
      }),
    );
  }

  /// Foto gravada numa abertura anterior do app.
  Future<String> oldPhoto() async {
    final name = await photos.save(Uint8List.fromList([1, 2, 3]));
    photos.fileFor(name).setLastModifiedSync(DateTime(2020));
    return name;
  }

  Future<InMemoryBoardRepository> boardsWith(CardContent content) async {
    final repository = InMemoryBoardRepository();
    final board = await repository.createBoard(name: 'Casa');
    await repository.addCard(board.id, content);
    return repository;
  }

  test('apaga a foto sem card e mantém a usada', () async {
    final used = await oldPhoto();
    final unused = await oldPhoto();
    final images = symbols();

    final report = await LibraryMaintenance(
      boards: await boardsWith(CardContent(imagePath: used)),
      symbols: images,
      photos: photos,
    ).run();

    expect(report!.removedPhotos, 1);
    expect(photos.fileFor(used).existsSync(), isTrue);
    expect(photos.fileFor(unused).existsSync(), isFalse);
  });

  test('foto usada em outro perfil não é apagada', () async {
    final other = await oldPhoto();
    final repository = await boardsWith(CardContent(imagePath: other));
    final profile = await repository.createProfile('B');
    await repository.selectProfile(profile.id);

    final report = await LibraryMaintenance(
      boards: repository,
      symbols: symbols(),
      photos: photos,
    ).run();

    expect(report!.removedPhotos, 0);
    expect(photos.fileFor(other).existsSync(), isTrue);
  });

  test('baixa o pictograma que falta', () async {
    final images = symbols();

    final report = await LibraryMaintenance(
      boards: await boardsWith(const CardContent(symbol: _symbol)),
      symbols: images,
      photos: photos,
    ).run();

    expect(report!.missingSymbols, 0);
    expect(images.isCached(_symbol), isTrue);
  });

  test('sem internet, informa quantos pictogramas faltam', () async {
    final report = await LibraryMaintenance(
      boards: await boardsWith(const CardContent(symbol: _symbol)),
      symbols: symbols(online: false),
      photos: photos,
    ).run();

    expect(report!.missingSymbols, 1);
  });

  test('se a leitura das pranchas falhar, nada é apagado', () async {
    final name = await oldPhoto();

    final report = await LibraryMaintenance(
      boards: _BrokenRepository(),
      symbols: symbols(),
      photos: photos,
    ).run();

    expect(report, isNull);
    expect(photos.fileFor(name).existsSync(), isTrue);
  });
}
