import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prifono_caa/features/board_file/data/symbol_downloader.dart';
import 'package:prifono_caa/features/symbols/data/arasaac_provider.dart';
import 'package:prifono_caa/features/symbols/data/symbol_image_store.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// PNG válido de 1×1 pixel (a store só confere a assinatura PNG).
final List<int> _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

SymbolRef _ref(int id) => SymbolRef(source: SymbolRef.arasaac, id: '$id');

SymbolImageStore _store(List<Uri> requests, {required bool online}) {
  final root = Directory.systemTemp.createTempSync('privox_import_');
  addTearDown(() => root.deleteSync(recursive: true));
  return SymbolImageStore(
    root: root,
    provider: ArasaacProvider(),
    client: MockClient((request) async {
      requests.add(request.url);
      if (!online) throw http.ClientException('sem rede');
      return http.Response.bytes(_png, 200);
    }),
  );
}

void main() {
  test('baixa o que falta, uma vez cada', () async {
    final requests = <Uri>[];
    final images = _store(requests, online: true);

    final missing = await SymbolDownloader(images).download([
      _ref(1),
      _ref(2),
      _ref(1),
    ]);

    expect(missing, 0);
    expect(requests, hasLength(2));
    expect(images.isCached(_ref(1)), isTrue);
  });

  test('o que já está no aparelho não é pedido de novo', () async {
    final requests = <Uri>[];
    final images = _store(requests, online: true);
    await images.ensure(_ref(1));
    requests.clear();

    expect(await SymbolDownloader(images).download([_ref(1)]), 0);
    expect(requests, isEmpty);
  });

  test('sem internet, desiste depois de três falhas seguidas', () async {
    final requests = <Uri>[];
    final images = _store(requests, online: false);

    final missing = await SymbolDownloader(images).download([
      for (var id = 1; id <= 6; id++) _ref(id),
    ]);

    expect(missing, 6);
    expect(requests, hasLength(SymbolDownloader.maxFailuresInARow));
  });
}
