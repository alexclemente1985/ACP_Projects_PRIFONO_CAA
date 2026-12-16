# Cópia local do flutter_tts (ACP Projects)

- Origem: `flutter_tts` 4.2.5 (https://github.com/dlutton/flutter_tts), licença MIT
  (arquivo `LICENSE` mantido, direitos de Daniel Lutton).
- Por que existe: a 4.2.5 aplica o Kotlin Gradle Plugin (KGP) no plugin, e o
  Flutter avisa que versões futuras vão falhar o build. Não há versão publicada
  migrada para o Kotlin embutido (verificado em 15/12/2026, ADR-078).
- O que mudou: só `android/build.gradle`, o `pubspec.yaml` (versão 4.2.5+1 e
  mínimos Flutter 3.44 / Dart 3.12) e o `CHANGELOG.md`. Código Kotlin, Swift e
  Dart idêntico ao original.
- Quando apagar esta pasta: quando o plugin publicar uma versão migrada. Aí:
  apagar `packages/flutter_tts`, voltar `flutter_tts: ^<versão>` no `pubspec.yaml`
  do app, rodar `flutter pub get` e conferir que o aviso do KGP não volta.
