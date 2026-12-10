import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_pdf/domain/printable_text.dart';
import 'package:prifono_caa/features/board_pdf/domain/sheet_footer.dart';

List<String> _lines({required bool pictogram, required bool photo}) {
  return sheetFooterLines(
    hasPictogram: pictogram,
    hasPhoto: photo,
    official: 'Oficial',
    localized: 'Traduzido',
    terms: 'Termos',
    photos: 'Fotos',
  );
}

void main() {
  test('o rodapé segue o que a folha tem', () {
    expect(_lines(pictogram: false, photo: false), isEmpty);
    expect(
      _lines(pictogram: true, photo: false),
      ['Oficial', 'Traduzido', 'Termos'],
    );
    expect(_lines(pictogram: false, photo: true), ['Fotos']);
    expect(
      _lines(pictogram: true, photo: true),
      ['Oficial', 'Traduzido', 'Termos', 'Fotos'],
    );
  });

  test('sem rodapé não se reserva altura', () {
    expect(sheetFooterHeight(0), 0);
    expect(sheetFooterHeight(4), greaterThan(sheetFooterHeight(1)));
  });

  test('a frase das fotos em espanhol é a sugerida pelo ARASAAC', () {
    // E-mail do ARASAAC de 09/12/2026: não reescrever sem avisá-los.
    expect(
      lookupAppLocalizations(const Locale('es')).pdfPhotosNotice,
      'Las fotografías incorporadas por el usuario son contenidos '
      'independientes y no forman parte de los recursos de ARASAAC.',
    );
  });

  test('cada parágrafo passa inteiro e cabe em duas linhas', () {
    for (final code in ['pt', 'es', 'en']) {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final text in [
        l10n.creditsArasaacOfficial,
        l10n.creditsArasaacBody,
        l10n.creditsArasaacTerms,
        l10n.pdfPhotosNotice,
      ]) {
        expect(printableText(text), text, reason: code);
        // Em retrato cabem uns 160 caracteres de 7 pt por linha.
        expect(text.length, lessThanOrEqualTo(280), reason: code);
      }
    }
  });
}
