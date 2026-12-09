/// De onde vem a foto de um card (ADR-064).
enum PhotoSource {
  /// Tira uma foto agora, com o app de câmera do aparelho.
  camera,

  /// Escolhe uma foto que já está no aparelho, pelo seletor do sistema.
  gallery,
}
