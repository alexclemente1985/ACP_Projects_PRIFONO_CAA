/// Por que uma imagem do aparelho não pôde virar foto de card (ADR-061,
/// ADR-064).
enum PhotoError {
  /// A imagem passa do limite de tamanho.
  tooLarge,

  /// O arquivo não é uma imagem que o app consiga ler.
  unreadable,

  /// A câmera ou o seletor de fotos não abriu.
  pickerFailed,

  /// A imagem foi lida, mas não deu para guardá-la no aparelho.
  saveFailed,
}

class PhotoException implements Exception {
  const PhotoException(this.kind);

  final PhotoError kind;

  @override
  String toString() => 'PhotoException($kind)';
}
