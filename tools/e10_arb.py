"""E10: textos da barra de frase em largura total nos três arquivos ARB.

Rodar da raiz do projeto: python3 tools/e10_arb.py
Saída esperada: "+4 chaves" em cada arquivo na 1ª vez e "+0 chaves" na 2ª.
Não reformata o que já existe: só acrescenta no fim.
"""

import json
import pathlib
import sys

KEYS = [
    "sentenceSpeakShort",
    "settingsSentenceBarSection",
    "settingsSentenceBarFullWidth",
    "settingsSentenceBarFullWidthHelp",
]

TEXTS = {
    "pt": [
        "Falar",
        "Barra de frase",
        "Usar a largura toda da tela",
        "No celular em pé, a frase ocupa uma linha inteira, com figuras maiores, e os botões ficam embaixo.",
    ],
    "es": [
        "Hablar",
        "Barra de frase",
        "Usar todo el ancho de la pantalla",
        "Con el teléfono en vertical, la frase ocupa una línea entera, con imágenes más grandes, y los botones quedan debajo.",
    ],
    "en": [
        "Speak",
        "Sentence bar",
        "Use the full screen width",
        "With the phone upright, the sentence takes a whole line, with larger pictures, and the buttons go below.",
    ],
}


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def main() -> None:
    for language, texts in TEXTS.items():
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added = [
            f'  "{key}": {json.dumps(value, ensure_ascii=False)}'
            for key, value in zip(KEYS, texts, strict=True)
            if key not in current
        ]
        if added:
            head = text.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            block = (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
            result = head + block
            json.loads(result)  # só grava se continuar sendo JSON válido
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{len(added)} chaves")


if __name__ == "__main__":
    main()
