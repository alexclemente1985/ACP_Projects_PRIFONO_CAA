import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:prifono_caa/features/photos/data/photo_processor.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';

img.Image _red(int width, int height) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(200, 30, 30));
  return image;
}

/// Acrescenta ao JPEG o bloco EXIF que as câmeras usam para dizer que a foto
/// está de lado.
Uint8List _withOrientation(Uint8List jpeg, int orientation) {
  final exif = <int>[
    0xFF, 0xE1, 0x00, 0x22, // APP1, 34 bytes
    0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // "Exif"
    0x4D, 0x4D, 0x00, 0x2A, 0x00, 0x00, 0x00, 0x08, // cabeçalho TIFF
    0x00, 0x01, // uma entrada
    0x01, 0x12, 0x00, 0x03, 0x00, 0x00, 0x00, 0x01, // orientação
    0x00, orientation, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, // fim
  ];
  return Uint8List.fromList([
    ...jpeg.take(2),
    ...exif,
    ...jpeg.skip(2),
  ]);
}

Matcher _fails(PhotoError kind) {
  return throwsA(
    isA<PhotoException>().having((error) => error.kind, 'kind', kind),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const processor = PhotoProcessor();

  Future<img.Image> process(Uint8List source) async {
    return img.decodeJpg(await processor.process(source))!;
  }

  test('reduz o maior lado a 500, mantendo a proporção', () async {
    final result = await process(img.encodePng(_red(1200, 600)));

    expect(result.width, 500);
    expect(result.height, 250);
  });

  test('não aumenta imagem pequena', () async {
    final result = await process(img.encodePng(_red(80, 60)));

    expect(result.width, 80);
    expect(result.height, 60);
  });

  test('respeita a orientação da câmera e tira os metadados', () async {
    // 600×300 gravada "de lado": em pé, ela é 300×600.
    final source = _withOrientation(img.encodeJpg(_red(600, 300)), 6);

    final output = await processor.process(source);
    final result = img.decodeJpg(output)!;

    expect(result.height, 500);
    expect(result.width, 250);
    expect(String.fromCharCodes(output), isNot(contains('Exif')));
  });

  test('fundo transparente vira branco', () async {
    final transparent = img.Image(width: 20, height: 20, numChannels: 4);

    final result = await process(img.encodePng(transparent));
    final pixel = result.getPixel(10, 10);

    expect(pixel.r, greaterThan(245));
    expect(pixel.g, greaterThan(245));
    expect(pixel.b, greaterThan(245));
  });

  test('recusa o que não é imagem', () async {
    await expectLater(
      processor.process(Uint8List.fromList([1, 2, 3, 4])),
      _fails(PhotoError.unreadable),
    );
  });

  test('recusa arquivo grande demais', () async {
    await expectLater(
      processor.process(Uint8List(PhotoProcessor.maxSourceBytes + 1)),
      _fails(PhotoError.tooLarge),
    );
  });
}
