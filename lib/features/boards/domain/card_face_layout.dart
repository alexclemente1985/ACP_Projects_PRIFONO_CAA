/// Como o card arruma a imagem e o nome (ADR-063).
///
/// Em célula baixa e larga (celular deitado, muitas linhas), imagem em cima do
/// nome deixaria a imagem quase invisível: ela vai para o lado.
abstract final class CardFaceLayout {
  /// Abaixo desta altura (dp) a célula é "baixa".
  static const double flatHeight = 100;

  /// E precisa ser pelo menos tantas vezes mais larga que alta.
  static const double flatRatio = 1.6;

  static bool imageBeside({required double width, required double height}) {
    return height < flatHeight && width >= height * flatRatio;
  }
}
