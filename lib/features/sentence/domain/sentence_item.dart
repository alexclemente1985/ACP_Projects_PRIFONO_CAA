import 'package:flutter/foundation.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/symbols/domain/symbol_ref.dart';

/// Uma palavra (ou frase curta) da barra de frase. Objeto de valor.
///
/// É uma "foto" do card no momento do toque: se o card for editado ou
/// excluído depois, a frase que já está na barra não muda.
@immutable
class SentenceItem {
  const SentenceItem({
    required this.label,
    required this.speech,
    this.symbol,
    this.imagePath,
    this.backgroundColor,
    this.wordClass,
  });

  /// O que a barra mostra: o mesmo rótulo do card.
  factory SentenceItem.fromContent(CardContent content) {
    return SentenceItem(
      label: content.label,
      speech: content.textToSpeak,
      symbol: content.symbol,
      imagePath: content.imagePath,
      backgroundColor: content.backgroundColor,
      wordClass: content.wordClass,
    );
  }

  /// Texto exibido na barra.
  final String label;

  /// Texto que entra na fala da frase (o "texto falado" do card, ou o rótulo).
  final String speech;

  final SymbolRef? symbol;

  /// Nome do arquivo da foto própria do card, se houver (ADR-061). Vale a foto
  /// no momento do toque: se o card trocar de foto depois, a ficha que já está
  /// na barra continua com a antiga (o arquivo só sai na abertura seguinte do
  /// app).
  final String? imagePath;

  /// Cor livre LEGADA em ARGB, igual à do card (ADR-038).
  final int? backgroundColor;

  /// Classe gramatical do card: define a cor da ficha (ADR-038).
  final WordClass? wordClass;

  @override
  bool operator ==(Object other) {
    return other is SentenceItem &&
        other.label == label &&
        other.speech == speech &&
        other.symbol == symbol &&
        other.imagePath == imagePath &&
        other.backgroundColor == backgroundColor &&
        other.wordClass == wordClass;
  }

  @override
  int get hashCode =>
      Object.hash(label, speech, symbol, imagePath, backgroundColor, wordClass);
}
