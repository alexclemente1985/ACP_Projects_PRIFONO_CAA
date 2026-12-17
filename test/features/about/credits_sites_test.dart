import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/l10n/app_localizations.dart';
import 'package:prifono_caa/features/about/credits_page.dart';

Widget _buildPage(Locale locale) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: const CreditsPage(),
  );
}

/// ADR-083: os sites aparecem por extenso dentro das frases (texto, sem link)
/// e o CRFa da fonoaudióloga está na frase do consultório, nos três idiomas.
void main() {
  const expected = <String, List<String>>{
    'pt': [
      'Desenvolvido por ACP Projects (https://acpsoftwareprojects.com.br/).',
      'Em parceria com o consultório PRIFONO, da fonoaudióloga '
          'Priscilla de Sá CRFa 1-16134 (https://fgaprisouzadesa.com.br/).',
    ],
    'es': [
      'Desarrollado por ACP Projects (https://acpsoftwareprojects.com.br/).',
      'En colaboración con la consulta PRIFONO, de la logopeda '
          'Priscilla de Sá CRFa 1-16134 (https://fgaprisouzadesa.com.br/).',
    ],
    'en': [
      'Developed by ACP Projects (https://acpsoftwareprojects.com.br/).',
      'In partnership with the PRIFONO clinic, by speech-language '
          'pathologist Priscilla de Sá CRFa 1-16134 '
          '(https://fgaprisouzadesa.com.br/).',
    ],
  };

  for (final entry in expected.entries) {
    testWidgets('mostra autoria, sites e CRFa por extenso em ${entry.key}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildPage(Locale(entry.key)));

      expect(find.text(entry.value[0]), findsOneWidget);
      expect(find.text(entry.value[1]), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('as constantes dos sites são os endereços completos usados na tela', () {
    expect(CreditsPage.makerSiteUrl, 'https://acpsoftwareprojects.com.br/');
    expect(CreditsPage.clinicSiteUrl, 'https://fgaprisouzadesa.com.br/');
  });
}
