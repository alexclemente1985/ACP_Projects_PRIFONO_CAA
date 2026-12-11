"""E9-5: a atribuição do ARASAAC passa a aparecer uma vez só (ADR-068).

Rodar da raiz do projeto: python3 tools/e9_5_arb.py
Remove a chave `creditsArasaacOfficial` dos três ARB. Saída esperada em cada
arquivo: "-1 chave(s)" na 1ª vez e "-0 chave(s)" na 2ª.
"""

import json
import pathlib
import re
import sys

KEY = "creditsArasaacOfficial"

# A linha inteira da chave, com a vírgula, sem reformatar o resto.
LINE = re.compile(r'^[ \t]*"%s":[ \t]*"(?:[^"\\\r\n]|\\.)*",[ \t]*\r?\n' % KEY, re.M)


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def main() -> None:
    results = []
    # Confere os três antes de gravar qualquer um.
    for language in ("pt", "es", "en"):
        path = find_arb(language)
        original = path.read_bytes().decode("utf-8")
        before = json.loads(original)
        removed = 0
        text = original
        if KEY in before:
            text, removed = LINE.subn("", original)
            expected = {k: v for k, v in before.items() if k != KEY}
            if removed != 1 or json.loads(text) != expected:
                sys.exit(f"{path}: não consegui remover {KEY}; nada foi gravado")
        results.append((path, original, text, removed))
    for path, original, text, removed in results:
        if text != original:
            path.write_bytes(text.encode("utf-8"))
        print(f"{path.name}: -{removed} chave(s)")


if __name__ == "__main__":
    main()
