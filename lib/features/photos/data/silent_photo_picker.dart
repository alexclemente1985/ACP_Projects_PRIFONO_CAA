import 'dart:typed_data';

import 'package:prifono_caa/features/photos/domain/photo_picker.dart';
import 'package:prifono_caa/features/photos/domain/photo_source.dart';

/// Não abre nada: é o padrão do `AppScope`, para os testes que não mexem em
/// fotos não precisarem passar um seletor. O `main.dart` entrega o real.
class SilentPhotoPicker implements PhotoPicker {
  const SilentPhotoPicker();

  @override
  Future<Uint8List?> pick(PhotoSource source) async => null;
}
