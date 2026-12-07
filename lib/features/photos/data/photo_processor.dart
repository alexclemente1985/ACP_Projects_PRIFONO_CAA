import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';

/// Transforma uma imagem do aparelho na foto do card (ADR-061): reduzida,
/// sobre fundo branco e regravada em JPEG. Regravar descarta os metadados do
/// original, inclusive o local onde a foto foi tirada.
class PhotoProcessor {
  const PhotoProcessor();

  /// Maior lado, o mesmo dos pictogramas (ADR-018).
  static const int maxSide = 500;
  static const int jpegQuality = 80;
  static const int maxSourceBytes = 25 * 1024 * 1024;

  /// Lança [PhotoException].
  Future<Uint8List> process(Uint8List source) async {
    if (source.length > maxSourceBytes) {
      throw const PhotoException(PhotoError.tooLarge);
    }
    final decoded = await _decode(source);
    try {
      return await _toJpeg(decoded);
    } finally {
      decoded.dispose();
    }
  }

  /// Quem decodifica é o próprio Flutter, já no tamanho final: uma foto de
  /// câmera inteira na memória pesa demais em aparelho simples.
  Future<ui.Image> _decode(Uint8List source) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(source);
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        // Só o maior lado é informado: o outro segue a proporção.
        getTargetSize: (width, height) {
          if (width <= maxSide && height <= maxSide) {
            return const ui.TargetImageSize();
          }
          return width >= height
              ? const ui.TargetImageSize(width: maxSide)
              : const ui.TargetImageSize(height: maxSide);
        },
      );
      try {
        final frame = await codec.getNextFrame();
        return frame.image;
      } finally {
        codec.dispose();
      }
    } on Object catch (_) {
      // Conteúdo de fora: qualquer falha de leitura é "imagem ilegível".
      throw const PhotoException(PhotoError.unreadable);
    }
  }

  Future<Uint8List> _toJpeg(ui.Image source) async {
    // Segunda conferência do limite: vale mesmo que o decodificador tenha
    // informado os lados trocados numa foto "de lado".
    final longest = math.max(source.width, source.height);
    final scale = longest > maxSide ? maxSide / longest : 1.0;
    final width = math.max(1, (source.width * scale).round());
    final height = math.max(1, (source.height * scale).round());

    // JPEG não tem transparência: sem o fundo, o transparente sairia preto.
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src)
      ..drawImageRect(
        source,
        ui.Rect.fromLTWH(
          0,
          0,
          source.width.toDouble(),
          source.height.toDouble(),
        ),
        ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
    final picture = recorder.endRecording();
    final flat = await picture.toImage(width, height);
    picture.dispose();

    try {
      final data = await flat.toByteData();
      if (data == null) throw const PhotoException(PhotoError.unreadable);
      final pixels = img.Image.fromBytes(
        width: width,
        height: height,
        bytes: data.buffer,
        bytesOffset: data.offsetInBytes,
        numChannels: 4,
      );
      return img.encodeJpg(pixels, quality: jpegQuality);
    } finally {
      flat.dispose();
    }
  }
}
