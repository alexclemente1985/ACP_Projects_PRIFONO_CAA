import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prifono_caa/features/photos/data/image_picker_photo_picker.dart';
import 'package:prifono_caa/features/photos/data/photo_processor.dart';
import 'package:prifono_caa/features/photos/domain/photo_exception.dart';
import 'package:prifono_caa/features/photos/domain/photo_source.dart';

/// O `ImagePicker` de mentira: guarda como foi chamado e devolve [result].
class _FakeImagePicker extends Fake implements ImagePicker {
  XFile? result;
  Object? error;

  ImageSource? source;
  double? maxWidth;
  double? maxHeight;
  int? imageQuality;
  bool? requestFullMetadata;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    this.source = source;
    this.maxWidth = maxWidth;
    this.maxHeight = maxHeight;
    this.imageQuality = imageQuality;
    this.requestFullMetadata = requestFullMetadata;
    final failure = error;
    if (failure != null) throw failure;
    return result;
  }
}

Matcher _fails(PhotoError kind) {
  return throwsA(
    isA<PhotoException>().having((error) => error.kind, 'kind', kind),
  );
}

void main() {
  late _FakeImagePicker fake;
  late ImagePickerPhotoPicker picker;

  setUp(() {
    fake = _FakeImagePicker();
    picker = ImagePickerPhotoPicker(picker: fake);
  });

  test('a câmera abre a câmera do sistema e devolve os bytes', () async {
    fake.result = XFile.fromData(Uint8List.fromList([1, 2, 3]));

    final bytes = await picker.pick(PhotoSource.camera);

    expect(fake.source, ImageSource.camera);
    expect(bytes, [1, 2, 3]);
  });

  test('a galeria abre o seletor de fotos', () async {
    fake.result = XFile.fromData(Uint8List.fromList([4, 5]));

    final bytes = await picker.pick(PhotoSource.gallery);

    expect(fake.source, ImageSource.gallery);
    expect(bytes, [4, 5]);
  });

  test('pede a imagem reduzida e sem acesso a toda a biblioteca', () async {
    fake.result = XFile.fromData(Uint8List.fromList([1]));

    await picker.pick(PhotoSource.gallery);

    // Reduzida pelo plugin: é o que converte HEIC em JPEG no Android.
    expect(fake.maxWidth, ImagePickerPhotoPicker.pickMaxSide);
    expect(fake.maxHeight, ImagePickerPhotoPicker.pickMaxSide);
    // Sem recomprimir à toa: o PhotoProcessor é quem regrava.
    expect(fake.imageQuality, isNull);
    // `false` dispensa o pedido de acesso à biblioteca no iOS.
    expect(fake.requestFullMetadata, isFalse);
  });

  test('quem desiste recebe null', () async {
    fake.result = null;

    expect(await picker.pick(PhotoSource.camera), isNull);
  });

  test('falha do plugin vira "não abriu"', () async {
    fake.error = PlatformException(code: 'camera_access_denied');

    await expectLater(
      picker.pick(PhotoSource.camera),
      _fails(PhotoError.pickerFailed),
    );
  });

  test('plugin ausente também vira "não abriu"', () async {
    fake.error = MissingPluginException();

    await expectLater(
      picker.pick(PhotoSource.gallery),
      _fails(PhotoError.pickerFailed),
    );
  });

  test('arquivo grande demais é recusado sem ser lido', () async {
    fake.result = XFile.fromData(
      Uint8List(PhotoProcessor.maxSourceBytes + 1),
    );

    await expectLater(
      picker.pick(PhotoSource.gallery),
      _fails(PhotoError.tooLarge),
    );
  });
}
