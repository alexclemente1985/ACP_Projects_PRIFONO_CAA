import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_pdf/domain/arasaac_footer.dart';
import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';

void main() {
  test('linhas repetidas ou vazias saem uma vez ou nenhuma', () {
    final lines = arasaacFooterLines(
      official: 'Texto oficial',
      localized: 'Texto oficial',
      terms: ' ',
    );

    expect(lines, ['Texto oficial']);
  });

  test('o texto da licença passa inteiro nos três idiomas', () {
    for (final code in ['pt', 'es', 'en']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final text in [
        l10n.creditsArasaacOfficial,
        l10n.creditsArasaacBody,
        l10n.creditsArasaacTerms,
      ]) {
        expect(printableText(text), text, reason: code);
      }
    }
  });
}
