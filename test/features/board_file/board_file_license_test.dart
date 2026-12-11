import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/board_file/presentation/board_file_export.dart';

void main() {
  for (final withPhotos in [false, true]) {
    test('LICENCA.txt traz a atribuição uma vez por idioma '
        '(fotos: $withPhotos)', () {
      final text = boardFileLicenseText(withPhotos: withPhotos);

      for (final code in ['pt', 'es', 'en']) {
        final l10n = lookupAppLocalizations(Locale(code));
        expect(
          l10n.creditsArasaacBody.allMatches(text),
          hasLength(1),
          reason: code,
        );
      }
      expect('Sergio Palao'.allMatches(text), hasLength(3));
      expect(text, isNot(contains('www.arasaac.org')));
    });
  }
}
