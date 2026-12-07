import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:prifono_caa/features/photos/data/photo_processor.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';

// Mede quanto as fotos ocupam depois de preparadas pelo app (ADR-061).
//
// NÃO faz parte da suíte de testes. Na raiz do projeto, apontando para uma
// pasta com fotos de OBJETOS (nada de pessoas) tiradas por celular:
//
//     FOTOS=~/Desktop/fotos_teste flutter test tools/medir_fotos_test.dart
//
// As fotos preparadas ficam em `build/fotos_amostra/` para conferir a olho
// (nitidez e se saíram em pé).

/// Espaço para fotos nos 25 MB da cópia do Android, deixando folga.
const _budgetBytes = 24 * 1024 * 1024;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'mede o tamanho das fotos preparadas',
    () async {
      final folder = Platform.environment['FOTOS'];
      if (folder == null) {
        markTestSkipped('defina a variável FOTOS');
        return;
      }
      final out = Directory('build/fotos_amostra')..createSync(recursive: true);
      final files = Directory(folder).listSync().whereType<File>().toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      var total = 0;
      var largest = 0;
      var count = 0;
      for (final file in files) {
        final source = await file.readAsBytes();
        try {
          final jpeg = await const PhotoProcessor().process(source);
          final size = img.decodeJpg(jpeg)!;
          count++;
          total += jpeg.length;
          if (jpeg.length > largest) largest = jpeg.length;
          File('${out.path}/$count.jpg').writeAsBytesSync(jpeg);
          debugPrint(
            '$count: ${source.length ~/ 1024} KB -> ${jpeg.length ~/ 1024} KB '
            '(${size.width}x${size.height})',
          );
        } on PhotoException catch (error) {
          debugPrint('não lida (${error.kind}): arquivo ignorado');
        }
      }
      if (count == 0) {
        debugPrint('Nenhuma imagem lida na pasta.');
        return;
      }
      final average = total ~/ count;
      debugPrint(
        'Fotos: $count | média ${average ~/ 1024} KB | maior '
        '${largest ~/ 1024} KB | cabem cerca de ${_budgetBytes ~/ average}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
