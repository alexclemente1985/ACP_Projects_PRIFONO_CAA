"""E9-3 correção 2: novo texto do diálogo "Incluir as fotos?" nos três ARB.

Rodar da raiz do projeto: python3 tools/e9_3_texto_arb.py
Saída esperada: "~1 texto atualizado" em cada arquivo na 1ª vez e "~0" na 2ª.
Só troca o VALOR da chave `boardFilePhotosBody`; não mexe em mais nada.
"""

import json
import pathlib
import re
import sys

KEY = "boardFilePhotosBody"

TEXTS = {
    "pt": "{count, plural, =1{O arquivo terá 1 foto própria, contando as das pranchas ligadas.} other{O arquivo terá {count} fotos próprias, contando as das pranchas ligadas.}} Ele não tem senha: quem o receber poderá ver as fotos. Sem as fotos, os cards ficam só com o texto e o pictograma.",
    "es": "{count, plural, =1{El archivo tendrá 1 foto propia, contando las de los tableros enlazados.} other{El archivo tendrá {count} fotos propias, contando las de los tableros enlazados.}} No tiene contraseña: quien lo reciba podrá ver las fotos. Sin las fotos, las tarjetas quedan solo con el texto y el pictograma.",
    "en": "{count, plural, =1{The file will have 1 own photo, counting those on linked boards.} other{The file will have {count} own photos, counting those on linked boards.}} It has no password: anyone who receives it can see the photos. Without the photos, cards keep only the text and the pictogram.",
}


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def main() -> None:
    for language, value in TEXTS.items():
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        if KEY not in json.loads(text):
            sys.exit(f"{path.name}: falta a chave {KEY}; rode antes tools/e9_3_arb.py")
        pattern = re.compile(r'^(\s*"%s":\s*)(".*?")(,?)[ \t]*(\r?)$' % KEY, re.M)
        new_line = json.dumps(value, ensure_ascii=False)
        changed = 0

        def swap(match: re.Match[str]) -> str:
            nonlocal changed
            if match.group(2) == new_line:
                return match.group(0)
            changed += 1
            return match.group(1) + new_line + match.group(3) + match.group(4)

        result = pattern.sub(swap, text)
        if changed:
            if json.loads(result)[KEY] != value:
                sys.exit(f"{path}: a troca não ficou como esperado; nada foi gravado")
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: ~{changed} texto(s) atualizado(s)")


if __name__ == "__main__":
    main()
