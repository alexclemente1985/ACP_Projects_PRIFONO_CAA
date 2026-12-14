"""E14-4: textos das boas-vindas do tutorial (ADR-077).

Rodar da raiz do projeto: python3 tools/e14_4_arb.py
Saída esperada em cada arquivo: "+5 chaves" na 1ª vez e "+0 chaves" na 2ª.
Só acrescenta chaves no fim.
"""

import json
import pathlib
import sys

# chave -> (pt, es, en)
TEXTS = {
    "tutorialWelcomeTitle": (
        "Olá!\nQue bom ter você aqui.",
        "¡Hola!\nQué bueno tenerte aquí.",
        "Hello!\nGreat to have you here.",
    ),
    "tutorialWelcomeSubtitle": (
        "O Privox ajuda você a se comunicar com imagens, palavras e voz.",
        "Privox te ayuda a comunicarte con imágenes, palabras y voz.",
        "Privox helps you communicate with pictures, words and voice.",
    ),
    "tutorialWelcomeCardTitle": (
        "Vamos começar, no seu ritmo?",
        "¿Empezamos a tu ritmo?",
        "Shall we start, at your own pace?",
    ),
    "tutorialWelcomeCardBody": (
        "Este tutorial mostra os primeiros passos. Você pode voltar e rever cada explicação.",
        "Este tutorial muestra los primeros pasos. Puedes volver y repasar cada explicación.",
        "This tutorial shows the first steps. You can go back and review each explanation.",
    ),
    "tutorialWelcomeButton": ("Conhecer o Privox", "Conocer Privox", "Discover Privox"),
}

LANGUAGES = ("pt", "es", "en")


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def main() -> None:
    results = []
    # Confere os três antes de gravar qualquer um.
    for position, language in enumerate(LANGUAGES):
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added = [
            f'  "{key}": {json.dumps(values[position], ensure_ascii=False)}'
            for key, values in TEXTS.items()
            if key not in current
        ]
        result = text
        if added:
            head = text.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            block = (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
            result = head + block
            json.loads(result)  # só grava se continuar sendo JSON válido
        results.append((path, text, result, len(added)))
    for path, text, result, count in results:
        if result != text:
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{count} chaves")


if __name__ == "__main__":
    main()
