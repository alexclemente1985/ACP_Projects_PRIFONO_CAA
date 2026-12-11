import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_pdf/domain/arasaac_footer.dart';
import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';

void main() {
  test('linha vazia não entra no rodapé', () {
    final lines = arasaacFooterLines(attribution: 'Atribuição', terms: ' ');

    expect(lines, ['Atribuição']);
  });

  test('a atribuição em espanhol é a que o ARASAAC mandou, uma vez só', () {
    // E-mail do ARASAAC de 11/12/2026: não reescrever sem avisá-los.
    final l10n = lookupAppLocalizations(const Locale('es'));
    final lines = arasaacFooterLines(
      attribution: l10n.creditsArasaacBody,
      terms: l10n.creditsArasaacTerms,
    );

    expect(
      lines.first,
      'Los símbolos pictográficos utilizados son propiedad del Gobierno de '
      'Aragón y han sido creados por Sergio Palao para ARASAAC '
      '(https://arasaac.org), que los distribuye bajo licencia Creative '
      'Commons (BY-NC-SA).',
    );
    expect(lines, hasLength(2));
    expect(lines.where((line) => line.contains('Sergio Palao')), hasLength(1));
  });

  test('o texto da licença passa inteiro nos três idiomas', () {
    for (final code in ['pt', 'es', 'en']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final text in [
        l10n.creditsArasaacBody,
        l10n.creditsArasaacTerms,
      ]) {
        expect(printableText(text), text, reason: code);
      }
    }
  });
}
