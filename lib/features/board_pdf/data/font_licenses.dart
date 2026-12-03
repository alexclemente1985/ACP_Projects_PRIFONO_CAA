import 'package:flutter/foundation.dart'
    show LicenseEntry, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// Texto da licença da fonte usada no PDF (SIL Open Font License 1.1).
const String liberationLicenseAsset = 'assets/fonts/OFL.txt';

/// A licença da Liberation Sans no formato da tela de licenças.
Stream<LicenseEntry> liberationFontLicense(AssetBundle bundle) async* {
  final text = await bundle.loadString(liberationLicenseAsset);
  yield LicenseEntryWithLineBreaks(const ['Liberation Sans'], text);
}

/// Chamado uma vez, na abertura do app. O texto só é lido se alguém abrir a
/// tela de licenças.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() => liberationFontLicense(rootBundle));
}
