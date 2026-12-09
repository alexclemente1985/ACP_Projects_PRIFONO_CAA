import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:prifono_caa/features/photos/data/photo_processor.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';
import 'package:prifono_caa/features/photos/domain/photo_picker.dart';
import 'package:prifono_caa/features/photos/domain/photo_source.dart';

/// Câmera e galeria pelo `image_picker` (ADR-064).
///
/// - Android: a câmera é o app de câmera do sistema (intent de captura), que
///   dispensa a permissão `CAMERA`; a galeria é o seletor de fotos do sistema,
///   que dispensa a permissão de mídia.
/// - iOS: `requestFullMetadata: false` evita o pedido de acesso à biblioteca
///   de fotos; o seletor (PHPicker) não precisa dele.
///
/// O plugin reduz a imagem antes de entregá-la (maior lado [pickMaxSide]).
/// Motivo: no Android, só assim a foto HEIC vira JPEG, e uma foto de câmera
/// de 100 megapixels não chega inteira à memória. O `PhotoProcessor` ainda
/// reduz de novo, a 500 px, e grava sem metadados.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  /// Maior lado, em pixels, que o plugin deve entregar.
  static const double pickMaxSide = 1600;

  final ImagePicker _picker;

  /// Android 15 ou anterior: usa o seletor de fotos novo do sistema quando o
  /// aparelho o tem. Chamar uma vez, antes do primeiro uso (`main.dart`).
  /// Em outras plataformas não faz nada.
  static void useAndroidPhotoPicker() {
    final platform = ImagePickerPlatform.instance;
    if (platform is ImagePickerAndroid) {
      platform.useAndroidPhotoPicker = true;
    }
  }

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: switch (source) {
          PhotoSource.camera => ImageSource.camera,
          PhotoSource.gallery => ImageSource.gallery,
        },
        maxWidth: pickMaxSide,
        maxHeight: pickMaxSide,
        requestFullMetadata: false,
      );
    } on Exception catch (_) {
      // Sem câmera, plugin ocupado, permissão negada: para a pessoa, tudo
      // isto é "não abriu".
      throw const PhotoException(PhotoError.pickerFailed);
    }
    if (file == null) return null;

    try {
      // Confere o tamanho antes de ler: um arquivo enorme não vai à memória.
      if (await file.length() > PhotoProcessor.maxSourceBytes) {
        throw const PhotoException(PhotoError.tooLarge);
      }
      return await file.readAsBytes();
    } on FileSystemException catch (_) {
      throw const PhotoException(PhotoError.unreadable);
    }
  }
}
