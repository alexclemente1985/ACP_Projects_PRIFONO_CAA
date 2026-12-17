/// Versão do app mostrada na abertura e nos Ajustes (E15-3, ADR-082).
///
/// Mantida à mão para não depender de plugin: deve ser IGUAL à `version:
/// nome+build` do `pubspec.yaml`. O teste `test/app/app_version_test.dart`
/// falha se divergirem, então ao subir a versão mude os dois.
const String appVersionName = '1.0.5';
const int appBuildNumber = 16;
