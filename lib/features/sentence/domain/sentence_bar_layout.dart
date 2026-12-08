import 'dart:ui' show Size;

/// Quando a barra de frase usa o layout empilhado do celular (ADR-062): a
/// frase numa linha inteira e os botões na linha de baixo.
abstract final class SentenceBarLayout {
  /// Abaixo desta largura a tela é "compacta" (a mesma faixa do Material).
  static const double compactWidth = 600;

  /// Em tela muito baixa (janela dividida) as duas linhas espremeriam a grade.
  static const double minHeight = 500;

  /// É um celular, em qualquer posição? Decide se a opção aparece nos Ajustes.
  static bool isPhone(Size screen) => screen.shortestSide < compactWidth;

  /// Esta tela, como está agora, comporta o layout empilhado? Celular em pé
  /// sim; deitado não (sobra largura e falta altura); tablet não.
  static bool fitsStacked(Size screen) {
    return screen.width < compactWidth && screen.height >= minHeight;
  }
}
