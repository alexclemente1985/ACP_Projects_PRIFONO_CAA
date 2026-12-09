import 'dart:typed_data';

import 'package:prifono_caa/features/photos/domain/photo_source.dart';

/// Quem abre a câmera ou o seletor de fotos do sistema (ADR-064).
///
/// É uma interface para a tela não depender do plugin: os testes entregam um
/// falso e o `main.dart` entrega o `ImagePickerPhotoPicker`.
abstract interface class PhotoPicker {
  /// Abre a câmera ou o seletor e devolve os bytes da imagem escolhida, ou
  /// `null` se a pessoa desistiu.
  ///
  /// Lança `PhotoException` se não abriu ou se a imagem passa do limite. Quem
  /// chama deve avisar o `EditModeController` (`runExternal`): enquanto o app
  /// de câmera está na frente, o modo de edição não pode travar.
  Future<Uint8List?> pick(PhotoSource source);
}
