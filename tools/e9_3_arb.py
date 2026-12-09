"""E9-3: textos do arquivo `.privox` com fotos nos três arquivos ARB.

Rodar da raiz do projeto: python3 tools/e9_3_arb.py
Saída esperada: "+6 chaves" em cada arquivo na 1ª vez e "+0 chaves" na 2ª.
Não reformata o que já existe: só acrescenta no fim. No português também
entra o `@boardFilePhotosBody`, que declara o parâmetro `count`.
"""

import json
import pathlib
import sys

KEYS = [
    "boardFilePhotosTitle",
    "boardFilePhotosBody",
    "boardFilePhotosInclude",
    "boardFilePhotosExclude",
    "boardFilePhotosTooLargeBody",
    "boardFilePhotosLicense",
]

TEXTS = {
    "pt": [
        "Incluir as fotos?",
        "{count, plural, =1{O arquivo terá 1 foto própria, contando as das pranchas ligadas.} other{O arquivo terá {count} fotos próprias, contando as das pranchas ligadas.}} Ele não tem senha: quem o receber poderá ver as fotos. Sem as fotos, os cards ficam só com o texto e o pictograma.",
        "Incluir fotos",
        "Sem fotos",
        "Com as fotos, o arquivo passa do limite de 40 MB. Você pode exportar sem as fotos.",
        "As fotos deste arquivo foram feitas ou escolhidas por quem criou as pranchas. Não são pictogramas do ARASAAC e não estão sob a licença do ARASAAC.",
    ],
    "es": [
        "¿Incluir las fotos?",
        "{count, plural, =1{El archivo tendrá 1 foto propia, contando las de los tableros enlazados.} other{El archivo tendrá {count} fotos propias, contando las de los tableros enlazados.}} No tiene contraseña: quien lo reciba podrá ver las fotos. Sin las fotos, las tarjetas quedan solo con el texto y el pictograma.",
        "Incluir fotos",
        "Sin fotos",
        "Con las fotos, el archivo supera el límite de 40 MB. Puedes exportarlo sin las fotos.",
        "Las fotos de este archivo fueron hechas o elegidas por quien creó los tableros. No son pictogramas de ARASAAC y no están bajo la licencia de ARASAAC.",
    ],
    "en": [
        "Include the photos?",
        "{count, plural, =1{The file will have 1 own photo, counting those on linked boards.} other{The file will have {count} own photos, counting those on linked boards.}} It has no password: anyone who receives it can see the photos. Without the photos, cards keep only the text and the pictogram.",
        "Include photos",
        "No photos",
        "With the photos, the file goes over the 40 MB limit. You can export it without the photos.",
        "The photos in this file were taken or chosen by whoever created the boards. They are not ARASAAC pictograms and are not under the ARASAAC license.",
    ],
}

# Só o modelo (português) declara os parâmetros.
META = {
    "boardFilePhotosBody": {
        "placeholders": {"count": {"type": "int"}},
    },
}


def find_arb(language: str) -> pathlib.Path:
    found = sorted(pathlib.Path("lib").rglob(f"app_{language}.arb"))
    if len(found) != 1:
        sys.exit(f"app_{language}.arb: esperado 1 arquivo em lib/, achei {len(found)}")
    return found[0]


def entry(key: str, value: str, language: str) -> list[str]:
    lines = [f'  "{key}": {json.dumps(value, ensure_ascii=False)}']
    if language == "pt" and key in META:
        meta = json.dumps(META[key], ensure_ascii=False, indent=2)
        meta = meta.replace("\n", "\n  ")
        lines.append(f'  "@{key}": {meta}')
    return lines


def main() -> None:
    for language, texts in TEXTS.items():
        if len(texts) != len(KEYS):
            sys.exit(f"{language}: {len(texts)} textos para {len(KEYS)} chaves")
        path = find_arb(language)
        text = path.read_bytes().decode("utf-8")
        current = json.loads(text)
        newline = "\r\n" if "\r\n" in text else "\n"
        added: list[str] = []
        count = 0
        for key, value in zip(KEYS, texts, strict=True):
            if key in current:
                continue
            count += 1
            added.extend(entry(key, value, language))
        if added:
            head = text.rstrip()
            if not head.endswith("}"):
                sys.exit(f"{path}: não termina com '}}'")
            head = head[:-1].rstrip()
            block = (",\n" + ",\n".join(added) + "\n}\n").replace("\n", newline)
            result = head + block
            json.loads(result)  # só grava se continuar sendo JSON válido
            path.write_bytes(result.encode("utf-8"))
        print(f"{path.name}: +{count} chaves")


if __name__ == "__main__":
    main()
