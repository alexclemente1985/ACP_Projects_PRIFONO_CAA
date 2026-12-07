/// Por que uma imagem do aparelho não pôde virar foto de card (ADR-061).
enum PhotoError { tooLarge, unreadable }

class PhotoException implements Exception {
  const PhotoException(this.kind);

  final PhotoError kind;

  @override
  String toString() => 'PhotoException($kind)';
}
