/// Nome de arquivo de uma foto de card (ADR-061): 32 dígitos hexadecimais e
/// `.jpg`. Está no domínio porque o arquivo `.privox` com fotos (ADR-065)
/// também usa esse nome como chave, e nada que venha de fora passa sem ele.
abstract final class PhotoName {
  static final RegExp _name = RegExp(r'^[0-9a-f]{32}\.jpg$');

  static bool isValid(String name) => _name.hasMatch(name);
}
